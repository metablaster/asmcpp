
<#
.SYNOPSIS
Assemble one or multiple ASM files

.DESCRIPTION
Assembles one or multiple ASM files and generates PDB and LST files
by using NASM assembler.
NASM assembler must be in PATH in order to be found by the script

.PARAMETER Configuration
Specifies build configuration, either Debug or Release

.PARAMETER Platform
Specify platform configuration, either x64 or x86 (Win32)

.PARAMETER ProjectType
Specify project type, either Console, GUI, dynamic library or static library

.PARAMETER ProjectDir
Specify path to project directory, which contains one or more assembly files.
Path to project may be relative to repository root directory

.PARAMETER FileName
Optionally specify single *.asm file which to assemble,
file name must be specified as file name only (without path specifier).
File extension (*.asm) may be omitted in which case *.asm is appended

.PARAMETER Flags
Additional flags passed to nasm assembler

.PARAMETER FromVS
Specify this parameter when using Visual Studio
This suppresses duplicate "Assembling: filename.asm" message which should be handled by VS file property

.EXAMPLE
PS> .\nasm.ps1 Debug x64 C:\dev\ProjectName hello_world

The command will generate:
C:\dev\ProjectName\Intermediate\x64\Debug\hello_world.obj
C:\dev\ProjectName\Intermediate\x64\Debug\hello_world.lst

.INPUTS
None. You cannot pipe objects to nasm.ps1

.OUTPUTS
None. nasm.ps1 does not generate any output

.NOTES
Example to call this script in VS custom build tool (command line per asm file)

VS project item -> custom build tool -> command line (Replace Console with correct "ProjectType"):
pwsh.exe -NoProfile -NonInteractive -WorkingDirectory $(SolutionDir) -ExecutionPolicy RemoteSigned -Command "& '$(SolutionDir)Scripts\nasm.ps1' $(Configuration) $(PlatformShortName) Console '$(ProjectDir)' %(Identity) -FromVS"
exit /b %errorlevel%

VS project item -> custom build tool -> Description:
Assembling: $(ProjectName)\%(Identity)

VS project item -> custom build tool -> Outputs:
$(IntDir)%(Filename).obj
$(IntDir)%(Filename).lst

Script error codes:
1 -> nasm.exe generated assembly time error
2 -> Path specified by ProjectDir not found
3 -> FileName parameter must be in the form of filename or filename.ext (no path)
4 -> Specified FileName not found in ProjectDir

.LINK
https://nasm.us/doc/nasmdoc0.html
#>

[CmdletBinding()]
param (
	[Parameter(Mandatory = $true)]
	[ValidateSet("Debug", "Release")]
	[string] $Configuration,

	[Parameter(Mandatory = $true)]
	[ValidateSet("x64", "x86")]
	[string] $Platform,

	[Parameter(Mandatory = $true)]
	[ValidateSet("Console", "GUI", "Dynamic", "Static")]
	[string] $ProjectType,

	[Parameter(Mandatory = $true)]
	[string] $ProjectDir,

	[Parameter()]
	[string] $FileName,

	[Parameter()]
	[string[]] $Flags,

	[Parameter()]
	[switch] $FromVS
)

$ErrorActionPreference = "Stop"
$InformationPreference = "Continue"
# $VerbosePreference = "Continue"
# $DebugPreference = "Continue"

Write-Debug -Message "[$($MyInvocation.InvocationName)] ParameterSet = $($PSCmdlet.ParameterSetName):$($PSBoundParameters | Out-String)"

# Directory separator
$sep = [System.IO.Path]::DirectorySeparatorChar

. $PSScriptRoot${sep}Invoke-Process.ps1
& $PSScriptRoot${sep}Set-DirStructure.ps1 $Configuration $Platform $ProjectDir -ErrorAction Stop

# $(ProjectDir) VS environment variable may have trailing backslash
$ProjectDir = $ProjectDir.TrimEnd($sep)

# System.Management.Automation.PathInfo
$Intermediate = Resolve-Path -Path "$ProjectDir${sep}Intermediate${sep}$Platform${sep}$Configuration" |
Select-Object -ExpandProperty Path

# NOTE: nasm.exe must be in PATH
$Assembler = "nasm"
if ($IsWindows)
{
	$Assembler += ".exe"
}

# Assembler timeout
$AsmTimeout = 5000

if (!(Test-Path -Path $ProjectDir))
{
	Write-Error -Category ObjectNotFound "The specified project directory was not found '$ProjectDir'"
	exit -2
}

# NOTE: Flags and their arguments must be supplied without spaces,
# otherwise arguments are treaded as additional file inputs
if ($IsWindows)
{
	if ($Configuration -eq "Debug")
	{
		$Flags += @(
			# generate debugging information: Codeview 8+
			# CodeView is a standalone debugger created by David Norris at Microsoft in 1985 as part of its development toolset
			"-gcv8"
		)
	}

	if ($Platform -eq "x64")
	{
		$Flags += @(
			# Output file format: Microsoft extended COFF for Win64 (x86-64)
			"-f Win64"
		)
	}
	else
	{
		$Flags += @(
			# Output file format: Microsoft extended COFF for Win32 (i386)
			"-f Win32"
		)
	}
}
elseif ($IsLinux)
{
	if ($Configuration -eq "Debug")
	{
		$Flags += @(
			# generate debugging information: ELF32 (i386) or (x86-64) dwarf
			"-gdwarf"
		)
	}

	if ($Platform -eq "x64")
	{
		$Flags += @(
			# Output file format: ELF64 (x86-64) (Linux, most Unix variants)
			"-f elf64"
		)
	}
	else
	{
		$Flags += @(
			# Output file format: ELF32 (i386) (Linux, most Unix variants)
			"-f elf32"
		)
	}
}

$ObjectFileExtension = if ($IsWindows) { "obj" } elseif ($IsLinux) { "o" }

if (![string]::IsNullOrEmpty($FileName))
{
	[System.IO.FileInfo] $FileInfo = "$ProjectDir${sep}$FileName"

	if ($FileInfo.Extension.Length -lt 2)
	{
		Write-Verbose -Message "Adding *.asm extension to '$FileName' file"
		$FileName = $FileName.TrimEnd(".")
		$FileName += ".asm"
		$FileInfo = "$ProjectDir${sep}$FileName"
	}

	if (!$FileInfo.Exists)
	{
		Write-Error -Category ObjectNotFound "The specified assembly file does not exist '$($FileInfo.Name)'"
		exit -4
	}

	$BaseName = $FileInfo.BaseName
	[string] $Arguments = "$Flags -o`"$Intermediate${sep}$BaseName.$ObjectFileExtension`" -l`"$Intermediate${sep}$BaseName.lst`" `"$($FileInfo.FullName)`""

	if (!$FromVS)
	{
		Write-Information -MessageData "Assembling: $($FileInfo.Name)"
	}

	Write-Verbose -Message "[$($MyInvocation.InvocationName)] $Assembler $Arguments"
	$ErrorStatus = Invoke-Process -Path $Assembler -NoNewWindow -Timeout $AsmTimeout -FromVS:$FromVS -ArgumentList $Arguments

	exit [int] $ErrorStatus
}
else
{
	$ErrorStatus = $false
	$AsmFiles = Get-ChildItem -Path $ProjectDir -Filter "*.asm" | Select-Object -ExpandProperty BaseName

	foreach ($File in $AsmFiles)
	{
		[string] $Arguments = "$Flags -o`"$Intermediate${sep}$File.$ObjectFileExtension`" -l`"$Intermediate${sep}$File.lst`" `"$ProjectDir${sep}$File.asm`""

		if (!$FromVS)
		{
			Write-Information -MessageData "Assembling: $File.asm"
		}

		Write-Verbose -Message "[$($MyInvocation.InvocationName)] $Assembler $Arguments"
		$ErrorStatus = (Invoke-Process $Assembler -NoNewWindow -Timeout $AsmTimeout -FromVS:$FromVS -ArgumentList $Arguments) -or $ErrorStatus
	}

	exit [int] $ErrorStatus
}
