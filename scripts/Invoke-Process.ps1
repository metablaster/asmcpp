
<#
.SYNOPSIS
Run process, format and redirect captured process output

.DESCRIPTION
Run process with or without arguments, set process timeout, capture and format output.
If target process produces an error, the error message is formatted and shown in addition
to standard output if any.

.PARAMETER Path
Executable name or path to application which to start.
Wildcard characters and relative paths are supported.

.PARAMETER ArgumentList
A collection of command-line arguments to use when starting the application

.PARAMETER NoNewWindow
Whether to use the operating system shell to start the process

.PARAMETER Timeout
The amount of time, in milliseconds, to wait for the associated process to exit.
Value 0 means an immediate return, and a value of -1 specifies an infinite wait.
The default wait time is 10000 (10 seconds).

.PARAMETER Credential
Optionally specify Windows user name and password to use when starting the process

.PARAMETER LoadUserProfile
Specify whether the Windows user profile is to be loaded from the registry
Because loading the profile can be time-consuming, it is best to use this value only if you must
access the information in the HKEY_CURRENT_USER registry key.

.PARAMETER WorkingDirectory
Set the working directory for the process to be started.
The WorkingDirectory property must be set if Credential (UserName and Password) is provided.

.PARAMETER FromVS
Specify this parameter when using Visual Studio
This suppresses duplicate "Assembling: filename.asm" message which should be handled by VS file property

.EXAMPLE
PS> Invoke-Process git.exe -ArgumentList "status" -NoNewWindow -Timeout 3000

.INPUTS
None. You cannot pipe objects to Invoke-Process

.OUTPUTS
[string]
[System.Threading.CancellationTokenSource]
[void]

.NOTES
TODO: NoNewWindow should be default
TODO: To implement LiteralPath parameter, it must be done with parameter sets.

.LINK
https://github.com/metablaster/WindowsFirewallRuleset/blob/master/Modules/Ruleset.Utility/Help/en-US/Invoke-Process.md

.LINK
https://docs.microsoft.com/en-us/dotnet/api/system.diagnostics.process

.LINK
https://docs.microsoft.com/en-us/dotnet/api/system.diagnostics.processstartinfo
#>
function Invoke-Process
{
	[CmdletBinding(PositionalBinding = $false, DefaultParameterSetName = "Default")]
	[OutputType([string], [System.Threading.CancellationTokenSource], [void])]
	Param (
		[Parameter(Mandatory = $true, Position = 0)]
		[SupportsWildcards()]
		[Alias("FilePath")]
		[string] $Path,

		[Parameter(Position = 1)]
		[string] $ArgumentList,

		[Parameter()]
		[switch] $NoNewWindow,

		[Parameter()]
		[ValidateRange(-1, [int32]::MaxValue)]
		[int32] $Timeout = 10000,

		[Parameter(Mandatory = $true, ParameterSetName = "Credential")]
		[PSCredential] $Credential,

		[Parameter(ParameterSetName = "Credential")]
		[switch] $LoadUserProfile,

		[Parameter()]
		[string] $WorkingDirectory,

		[Parameter()]
		[switch] $FromVS
	)

	$ErrorActionPreference = "Stop"
	$InformationPreference = "Continue"
	# $VerbosePreference = "Continue"
	# $DebugPreference = "Continue"

	Write-Debug -Message "[$($MyInvocation.InvocationName)] ParameterSet = $($PSCmdlet.ParameterSetName):$($PSBoundParameters | Out-String)"
	$CommandName = Split-Path -Path $Path -Leaf

	# [System.Management.Automation.ApplicationInfo]
	$Command = Get-Command -Name $Path -CommandType Application -ErrorAction Ignore |
	Select-Object -First 1

	# Can be, not found or there are multiple matches
	if (($Command | Measure-Object).Count -eq 0)
	{
		Write-Error -Category ObjectNotFound -TargetObject $Path `
			-Message "Application '$CommandName' was not found"
		return $false
	}

	Write-Debug -Message "[$($MyInvocation.InvocationName)] Using '$CommandName' executable from $($Command.Source)"

	$CommandName = $Command.Name
	$Process = New-Object System.Diagnostics.Process

	# The application or document to start
	$Process.StartInfo.FileName = $Command.Path

	# Whether the textual output of an application is written to the StandardOutput stream
	$Process.StartInfo.RedirectStandardOutput = $true

	# Whether the error output of an application is written to the StandardError stream
	$Process.StartInfo.RedirectStandardError = $true

	# Whether to start the process in a new window
	$Process.StartInfo.CreateNoWindow = $NoNewWindow

	# Whether to use the operating system shell to start the process
	# If the UserName property is not null or an empty string, the UseShellExecute property must be false
	$Process.StartInfo.UseShellExecute = $false

	if (![string]::IsNullOrEmpty($WorkingDirectory))
	{
		# When UseShellExecute property is false, sets the working directory for the process to be started.
		# When UseShellExecute is true, sets the directory that contains the process to be started.
		$Process.StartInfo.WorkingDirectory = $WorkingDirectory
	}

	if ($PSCmdlet.ParameterSetName -eq "Credential")
	{
		# The user name to use when starting the process
		$Process.StartInfo.UserName = $Credential.UserName

		# The user password to use when starting the process
		$Process.StartInfo.Password = $Credential.Password

		if ($LoadUserProfile)
		{
			$Process.StartInfo.LoadUserProfile = $LoadUserProfile
		}
	}

	if ($ArgumentList)
	{
		# A collection of command-line arguments to use when starting the application
		$Process.StartInfo.Arguments = $ArgumentList
		Write-Debug -Message "[$($MyInvocation.InvocationName)] $CommandName argument list is '$ArgumentList'"
	}

	try
	{
		Write-Verbose -Message "[$($MyInvocation.InvocationName)] Starting process '$CommandName'"

		# true if a process resource is started; false if no new process resource is started
		if (!$Process.Start())
		{
			Write-Error -Category InvalidResult -TargetObject $Process -Message "Starting process '$CommandName' failed"
			return $false
		}
	}
	catch [System.ComponentModel.Win32Exception]
	{
		Write-Error -Category InvalidOperation -TargetObject $Process `
			-Message "There was an error in starting process '$CommandName'"
		return $false
	}
	catch [System.InvalidOperationException]
	{
		Write-Error -Category InvalidOperation -TargetObject $Process -Message $_.Exception.Message
		return $false
	}
	catch
	{
		Write-Error -Category NotSpecified -TargetObject $Process -Message $_.Exception.Message
		return $false
	}

	try
	{
		if ($Timeout -ge 0)
		{
			Write-Verbose -Message "Waiting up to $($Timeout / 1000) seconds for process '$CommandName' to finish ..."

			# true if the associated process has exited, otherwise false
			$StatusWait = $Process.WaitForExit($Timeout)

			if (!$StatusWait)
			{
				Write-Warning -Message "Process '$CommandName' is taking too long, aborting ..."
			}
		}
		else
		{
			$StatusWait = $true
			Write-Verbose -Message "Waiting infinitely for process '$CommandName' to finish ..."

			$Process.WaitForExit()
		}
	}
	catch
	{
		$StatusWait = $false
		Write-Error -ErrorRecord $_
	}

	if (!$StatusWait)
	{
		try
		{
			# Immediately stops the associated process, and optionally its child/descendent processes (true)
			$Process.Kill($true)
		}
		catch [System.NotSupportedException]
		{
			Write-Error -Category NotEnabled -TargetObject $Process `
				-Message "Killing a process is available only for processes running on the local computer"
		}
		catch [System.ComponentModel.Win32Exception]
		{
			Write-Error -Category InvalidOperation -TargetObject $Process `
				-Message "The process '$CommandName' could not be terminated"
		}
		catch # [System.InvalidOperationException]
		{
			# TODO: Will be triggered in Windows PowerShell but not in Core (run unit test to repro)
			Write-Error -Category NotSpecified -TargetObject $Process `
				-Message "There is no process associated with this Process object"
		}

		return $false
	}

	[bool] $ErrorStatus = $false
	Write-Verbose -Message "[$($MyInvocation.InvocationName)] Starting synchronous read"

	# true if the current stream position is at the end of the stream
	while (!$Process.StandardOutput.EndOfStream)
	{
		# MSDN: Reads a line of characters from the current stream and returns the data as [string]
		# Methods such as Read, ReadLine, and ReadToEnd perform synchronous read operations
		# on the output stream of the process
		$StreamLine = $Process.StandardOutput.ReadLine()

		if (![string]::IsNullOrEmpty($StreamLine))
		{
			$ErrorStatus = $false
			Write-Debug -Message "[$($MyInvocation.InvocationName)] StandardOutput StreamLine is: '$StreamLine'"

			if ($CommandName -match "ml(64)?\.exe")
			{
				# Unlike nasm, masm prints file being assembled
				$AssemblingRegex = [regex]::Match($StreamLine, "Assembling:\s+([A-Za-z]:(\\|\w|\s|-)+\.[A-Za-z]{1,3})")

				if (!$FromVS -and $AssemblingRegex.Success)
				{
					$MasmMessage = "Assembling: $(Split-Path $AssemblingRegex.Groups[1].Value -Leaf)"
					Write-Information -Tags $MyInvocation.InvocationName -Message $MasmMessage
				}

				# Convert:
				# c:\dev\GitHub\ASM\Project\main.asm(2) : error A2008:syntax error : .
				# to:
				# main.asm(2) : error A2008:syntax error : .
				$SyntaxError = [regex]::Match($StreamLine, "(?<!\\(\w|\s|-))(\w|\s|-)+\.[A-Za-z]{1,3}\(\d+\).+$")

				# Catch assembler command line error
				$CommandError = [regex]::Match($StreamLine, "^MASM\s:\s(fatal|warning|error)\s(.*)$")

				if ($SyntaxError.Success)
				{
					$ErrorStatus = $true
					Write-Information -Tags $MyInvocation.InvocationName -Message $SyntaxError.Groups[0].Value
				}
				elseif ($CommandError.Success)
				{
					Write-Information -Tags $MyInvocation.InvocationName -Message $CommandError.Groups[0].Value
				}

				if (!$AssemblingRegex.Success -and !$SyntaxError.Success -and !$CommandError.Success)
				{
					Write-Error -Category ParserError -TargetObject $StreamLine -Message "StandardOutput regex operation failed for '$StreamLine'"
				}
			}
			else
			{
				Write-Information -Tags $MyInvocation.InvocationName -MessageData $StreamLine
			}
		}

		Write-Debug -Message "[$($MyInvocation.InvocationName)] Sleeping..."
		Start-Sleep -Milliseconds 300
	}

	while (!$Process.StandardError.EndOfStream)
	{
		$StreamLine = $Process.StandardError.ReadLine()

		if (![string]::IsNullOrEmpty($StreamLine))
		{
			$ErrorStatus = $true
			Write-Debug -Message "[$($MyInvocation.InvocationName)] StandardError StreamLine is: '$StreamLine'"

			if ($CommandName -match "nasm(\.exe)?")
			{
				# Convert:
				# C:\dev\GitHub\Assembly\Hello world\hello_world.asm:21: error: invalid combination of opcode and operands
				# to:
				# hello_world.asm:21: error: invalid combination of opcode and operands
				$SyntaxError = [regex]::Match($StreamLine, "(?<!\\(\w|\s|-))(\w|\s|-)+\.[A-Za-z]{1,3}:\d+:.+$")

				# Catch assembler command line error
				$CommandError = [regex]::Match($StreamLine, ".*(fatal|warning|error):.*")

				if ($SyntaxError.Success)
				{
					Write-Information -Tags $MyInvocation.InvocationName -Message $SyntaxError.Groups[0].Value
				}
				elseif ($CommandError.Success)
				{
					Write-Information -Tags $MyInvocation.InvocationName -Message $CommandError.Groups[0].Value
				}
				else
				{
					Write-Error -Category ParserError -TargetObject $StreamLine -Message "StandardError regex operation failed for '$StreamLine'"
				}
			}
			else
			{
				# NOTE: MASM prints errors to standard stream above
				Write-Information -Tags $MyInvocation.InvocationName -Message $StreamLine
			}
		}

		Write-Debug -Message "[$($MyInvocation.InvocationName)] Sleeping..."
		Start-Sleep -Milliseconds 300
	}

	# MSDN: The Close method causes the process to stop waiting for exit if it was waiting,
	# closes the process handle, and clears process-specific properties.
	# NOTE: Close does not close the standard output, input, and error readers and writers in
	# case they are being referenced externally
	Write-Debug -Message "[$($MyInvocation.InvocationName)] Closing process '$CommandName'"
	$Process.Close()
	return $ErrorStatus
}
