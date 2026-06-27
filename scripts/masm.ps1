
<#
.SYNOPSIS
Assemble one or multiple ASM files

.DESCRIPTION
Assembles one or multiple ASM files and generates PDB and LST files
by using NASM assembler.
NASM assembler must be in PATH in order to be found by the script

.PARAMETER Configuration
Specify VS project configuration, either Debug or Release

.PARAMETER Platform
Specify VS platform configuration, either x64 or x86 (Win32)

.PARAMETER ProjectType
Specify project type, either Console, GUI, dynamic library or static library

.PARAMETER ProjectDir
Specify path to VS project, which contains one or more assembly files.
Path to project may be relative to repository root directory

.PARAMETER FileName
Specify single *.asm file which is to be assembled,
file name must be specified as file name only (without path specifier).
File extension (*.asm) may be omitted

.PARAMETER FromVS
Specify this parameter when using Visual Studio or when running VSCode from developer prompt
This suppresses duplicate "Assembling: filename.asm" message which should be handled by VS file property
If VSCode is run from developer prompt then build process is faster since environment doens't need to be imported

.PARAMETER Flags
Additional flags passed to assembler

.EXAMPLE
PS> .\assemble.ps1 Debug x64 C:\dev\HelloWorld\ProjectName hello_world

The command will generate:
C:\dev\HelloWorld\ProjectName\Intermediate\x64\Debug\hello_world.obj
C:\dev\HelloWorld\ProjectName\Intermediate\x64\Debug\hello_world.lst

.INPUTS
None. You cannot pipe objects to assemble.ps1

.OUTPUTS
None. assemble.ps1 does not generate any output

.NOTES
Example to call this script in VS custom build tool (command line per asm file)

VS project item -> custom build tool -> command line (Replace Console with correct "ProjectType"):
pwsh.exe -NoProfile -NonInteractive -WorkingDirectory $(SolutionDir) -ExecutionPolicy RemoteSigned -Command "& '$(SolutionDir)Scripts\masm.ps1' $(Configuration) $(PlatformShortName) Console '$(ProjectDir)' %(Identity) -FromVS"
exit /b %errorlevel%

VS project item -> custom build tool -> Description:
Assembling: $(ProjectName)\%(Identity)

VS project item -> custom build tool -> Outputs:
$(IntDir)%(Filename).obj

Script error codes:
1 -> nasm.exe generated assembly time error
2 -> Path specified by ProjectDir not found
3 -> FileName parameter must be in form of filename or filename.exe (no path)
4 -> Specified FileName not found in ProjectDir

.LINK
https://docs.microsoft.com/en-us/cpp/assembler/masm/ml-and-ml64-command-line-reference
#>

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
	[switch] $FromVS,

	[Parameter()]
	[string[]] $Flags
)

$StopWatch = [System.Diagnostics.Stopwatch]::new()
$StopWatch.Start()

$ErrorActionPreference = "Stop"
$InformationPreference = "Continue"
#$VerbosePreference = "Continue"
#$DebugPreference = "Continue"

Write-Debug -Message "[$($MyInvocation.InvocationName)] ParameterSet = $($PSCmdlet.ParameterSetName):$($PSBoundParameters | Out-String)"

if (!$IsWindows)
{
	Write-Error -Category NotEnabled -Message "This script runs on Windows only"
}

& $PSScriptRoot\Set-DirStructure.ps1 $Configuration $Platform $ProjectDir -ErrorAction Stop

# $(ProjectDir) VS environment variable may have trailing backslash
$ProjectDir = $ProjectDir.TrimEnd($sep)

# System.Management.Automation.PathInfo
$Intermediate = Resolve-Path -Path "$ProjectDir\Intermediate\$Platform\$Configuration" |
Select-Object -ExpandProperty Path

$VSInstallerPath = "C:\Program Files (x86)\Microsoft Visual Studio\Installer"
$VsInstallPath = & $VSInstallerPath\vswhere.exe -latest -prerelease -property installationPath

# Import-Module "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
# Get-Help Enter-VsDevShell
# Enter-VsDevShell dcb247d1 -SkipAutomaticLocation -DevCmdArguments "-arch=x64" -VsInstallPath $VsInstallPath

if (!$FromVS)
{
	. $PSScriptRoot\Invoke-Environment.ps1
}

. $PSScriptRoot\Invoke-Process.ps1

if ($Platform -eq "x64")
{
	$Assembler = "ml64.exe"
	if (!$FromVS)
	{
		Invoke-Environment "$VsInstallPath\VC\Auxiliary\Build\vcvars64.bat"
	}
}
else
{
	$Assembler = "ml.exe"
	if (!$FromVS)
	{
		Invoke-Environment "$VsInstallPath\VC\Auxiliary\Build\vcvars32.bat"
	}
}

# Assembler timeout
$AsmTimeout = 5000

if (!(Test-Path -Path $ProjectDir))
{
	Write-Error -Category ObjectNotFound "The specified project directory not found '$ProjectDir'"
	exit -2
}

$Flags += @(
	# Suppresses messages for successful assembly
	"/nologo"
	# Preserves case in public and extern symbols
	"/Cx"
	# Preserves case of all user identifiers
	"/Cp"
	# Sets the warning level, where level = 0, 1, 2, or 3
	"/W3"
	# Use SHA256 for checksum in debug info
	"/ZH:SHA_256"
	"/D WIN32_LEAN_AND_MEAN"
	"/D NOMINMAX"
	"/D STRICT"
	"/D _UNICODE"
	"/D UNICODE"
	"/D _MT"
	"/D _DLL"
)

if ($Configuration -eq "Debug")
{
	$Flags += @(
		# Generates CodeView information in object file
		"/Zi"
		# Generates line-number information in object file
		"/Zd"
		"/D _DEBUG"
	)
}
else
{
	$Flags += @(
		"/D NDEBUG"
	)
}

if ($ProjectType -eq "Console")
{
	$Flags += @(
		"/D _CONSOLE"
	)
}
elseif ($ProjectType -eq "GUI")
{
	$Flags += @(
		"/D _WINDOWS"
	)
}
elseif ($ProjectType -eq "Dynamic")
{
	$Flags += @(
		"/D _USRDLL"
		"/D _WINDLL"
		"/D _WINDOWS"
	)
}
else
{
	$Flags += @(
		"/D _LIB"
	)
}

if ($Platform -eq "x86")
{
	$Flags += @(
		# Marks the object file: either it contains no exception handlers, or it contains exception handlers that are all declared with .SAFESEH
		"/safeseh"
		# Generates common object file format (COFF) type of object module. Required for Win32 assembly language development.
		"/coff"
		"/D WIN32"
	)
}

if (![string]::IsNullOrEmpty($FileName))
{
	[System.IO.FileInfo] $FileInfo = $FileName

	if ($FileInfo.Extension.Length -lt 2)
	{
		Write-Verbose -Message "Adding *.asm extension to '$FileName' file"
		$FileName = $FileName.TrimEnd(".")
		$FileName += ".asm"
		$FileInfo = "$ProjectDir\$FileName"
	}

	if (!$FileInfo.Exists)
	{
		Write-Error -Category ObjectNotFound "The specified assembly file does not exist '$($FileInfo.Name)'"
		exit -4
	}

	$BaseName = $FileInfo.BaseName

	# NOTE: because ML and ML64 can accept several /c options, any corresponding /Fo options must be specified before /c.
	[string] $Arguments = "/Fo`"$Intermediate\$BaseName.obj`" /c /Fl`"$Intermediate\$BaseName.lst`" $Flags `"$($FileInfo.FullName)`""

	Write-Verbose -Message "[$($MyInvocation.InvocationName)] $Assembler $Arguments"
	$ErrorStatus = Invoke-Process -Path $Assembler -NoNewWindow -Timeout $AsmTimeout -FromVS:$FromVS -ArgumentList $Arguments

	$StopWatch.Stop()

	$TotalSeconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Seconds
	$TotalMiliseconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Milliseconds
	Write-Information -Tags $ThisScript -MessageData "INFO: Assembly time: $TotalSeconds seconds and $TotalMiliseconds miliseconds"

	exit [int] $ErrorStatus
}
else
{
	$ErrorStatus = $false
	$AsmFiles = Get-ChildItem -Path $ProjectDir -Filter "*.asm" | Select-Object -ExpandProperty BaseName

	foreach ($File in $AsmFiles)
	{
		[string] $Arguments = "/Fo`"$Intermediate\$File.obj`" /c /Fl`"$Intermediate\$File.lst`" $Flags `"$ProjectDir\$File.asm`""

		Write-Debug -Message "$Assembler $Arguments"
		$ErrorStatus = (Invoke-Process $Assembler -NoNewWindow -Timeout $AsmTimeout -FromVS:$FromVS -ArgumentList $Arguments) -or $ErrorStatus
	}

	$StopWatch.Stop()

	$TotalSeconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Seconds
	$TotalMiliseconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Milliseconds
	Write-Information -Tags $ThisScript -MessageData "INFO: Assembly time: $TotalSeconds seconds and $TotalMiliseconds miliseconds"

	exit [int] $ErrorStatus
}
