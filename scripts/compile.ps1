
<#
.SYNOPSIS
Compile one or multiple cpp files

.DESCRIPTION
Compiles one or multiple cpp files and generates output files such as object files
and assembler listing files.

.PARAMETER Configuration
Specify project configuration, either Debug or Release

.PARAMETER Platform
Specify platform configuration, either x64 or x86

.PARAMETER ProjectType
Specify project type, either Console, GUI, dynamic library or static library

.PARAMETER ProjectDir
Specify path to project directory, which contains one or more cpp files.
Path to project may be relative to repository root directory

.PARAMETER FileName
Specify single *.cpp file which is to be compiled,
file name must be specified as file name only (without path specifier).
File extension (*.cpp) may be omitted

.PARAMETER FromVS
Specify this parameter when running VSCode from developer prompt
If VSCode is run from developer prompt then build process is faster since environment doens't need to be imported

.PARAMETER Flags
Additional flags passed to compiler

.EXAMPLE
PS> .\compile.ps1 Debug x64 C:\dev\HelloWorld\ProjectName hello_world.cpp

The command will generate the following files in windows:
C:\dev\HelloWorld\ProjectName\Intermediate\x64\Debug\hello_world.obj
C:\dev\HelloWorld\ProjectName\Intermediate\x64\Debug\hello_world.asm
C:\dev\HelloWorld\ProjectName\Intermediate\x64\Debug\vc143.pdb
C:\dev\HelloWorld\ProjectName\Intermediate\x64\Debug\vc143.ipdb

.INPUTS
None. You cannot pipe objects to compile.ps1

.OUTPUTS
None. compile.ps1 does not generate any output

.NOTES
To use Windows compiler cl.exe in install C++ dev tools from Visual Studio
To use linux g++ compiler run "apt install g++"


.LINK
https://learn.microsoft.com/en-us/cpp/build/reference/compiler-options-listed-alphabetically

.LINK
https://linux.die.net/man/1/g++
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
$VerbosePreference = "Continue"
#$DebugPreference = "Continue"

Write-Debug -Message "[$($MyInvocation.InvocationName)] ParameterSet = $($PSCmdlet.ParameterSetName):$($PSBoundParameters | Out-String)"

# Directory separator
$sep = [System.IO.Path]::DirectorySeparatorChar

. $PSScriptRoot${sep}Invoke-Environment.ps1
. $PSScriptRoot${sep}Invoke-Process.ps1
& $PSScriptRoot${sep}Set-DirStructure.ps1 $Configuration $Platform $ProjectDir -ErrorAction Stop

# $(ProjectDir) VS environment variable may have trailing backslash
$ProjectDir = $ProjectDir.TrimEnd($sep)

# System.Management.Automation.PathInfo
$Intermediate = Resolve-Path -Path "$ProjectDir${sep}Intermediate${sep}$Platform${sep}$Configuration" |
Select-Object -ExpandProperty Path

if (!$FromVS -and $IsWindows)
{
	$VSInstallerPath = "C:\Program Files (x86)\Microsoft Visual Studio\Installer"
	$VsInstallPath = & $VSInstallerPath\vswhere.exe -latest -prerelease -property installationPath

	# Import-Module "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
	# Get-Help Enter-VsDevShell
	# Enter-VsDevShell dcb247d1 -SkipAutomaticLocation -DevCmdArguments "-arch=x64" -VsInstallPath $VsInstallPath
}

if (!(Test-Path -Path $ProjectDir))
{
	Write-Error -Category ObjectNotFound "The specified project directory not found '$ProjectDir'"
	exit -2
}

# Compiler timeout
$CompilerTimeout = 30000 # 30 seconds

# Compiler to use
if ($IsWindows)
{
	$Compiler = "cl.exe"

	# Compiler options
	$Flags += @(
		# Compiles without linking
		"/c"
		# Specifies both the source character set and the execution character set as UTF-8
		"/utf-8"
		# Supports native C++ Just My Code debugging
		"/JMC"
		# Enables experimental compiler support for C++ Standard modules
		"/experimental:module"
		# Compiler option to specify standards-conforming compiler behavior
		"/permissive-"
		# Build with multiple processes
		"/MP"
		# Buffer Security Check
		"/GS"
		# Enforce type conversion rules
		"/Zc:rvalueCast"
		# Compile files as C++
		"/TP"
		# Disable the Auto-parallelizer feature of the compiler to automatically parallelize loops in your code
		"/Qpar-"
		# Enable the conforming preprocessor
		"/Zc:preprocessor"
		# Enable all warnings
		# TODO: /Wall hangs build process when compling C++ code
		"/W4"
		# Enable Function-Level Linking (required for edit and continue)
		"/Gy"
		# generates an assembler listing file for each translation unit in the compilation in UTF-8 format
		"/FAu"
		# wchar_t Is Native Type
		"/Zc:wchar_t"
		# Program Database for Edit And Continue
		"/ZI"
		# Disable Minimal Rebuild
		"/Gm-"
		# Enable Additional Security Checks
		"/sdl"
		# Remove unreferenced COMDAT
		"/Zc:inline"
		#  tells the compiler to assume that all linked implementations of operator new and custom allocators conform to the C++ standard and throw on allocation failure
		"/Zc:throwingNew"
		# Preserves the source expression ordering and rounding properties of floating-point code when it generates and optimizes object code
		"/fp:precise"
		# Disables generating code to ensur that any unmasked floating-point exceptions are raised at the exact point at which they occur
		"/fp:except-"
		# Report Internal Compiler Errors
		"/errorReport:prompt"
		# Disable treating all compiler warnings as errors
		"/WX-"
		# Force Conformance in for Loop Scope
		"/Zc:forScope"
		# C standard
		# "/std:c17"
		# Enable Run-Time Type Information
		"/GR"
		# specifies the __cdecl calling convention for all functions except C++ member functions and functions that are marked __stdcall, __fastcall, or __vectorcall
		"/Gd"
		# Disable OpenMP Support
		"/openmp-"
		# C++ standard
		"/std:c++20"
		# Exception handling model
		"/EHsc"
		# Suppress Startup Banner
		"/nologo"
		# Specify the display of error and warning location information, includes the column where the issue was found
		"/diagnostics:column"
		"/D WIN32_LEAN_AND_MEAN"
		"/D NOMINMAX"
		"/D BOOST_ALL_DYN_LINK"
		"/D STRICT"
		"/D _UNICODE"
		"/D UNICODE"
		"/I'C:\dev\Libraries\boost_1_81_0'"
		# Project database file
		"/Fd`"$Intermediate\vc143.pdb`""
		# Module Output File Name
		"/ifcOutput"
		$Intermediate
	)

	if ($Configuration -eq "Debug")
	{
		$Flags += @(
			# Turns off all optimizations in the program and speeds compilation
			"/Od"
			# Allows expansion only of functions marked inline, __inline, or __forceinline, or in a C++ member function defined in a class declaration
			"/Ob1"
			# Disable string pooling
			"/GF-"
			# Reports when a variable is used without having been initialized
			# Enables stack frame run-time error checking
			"/RTC1"
			# Defines _DEBUG, _MT, and _DLL and causes the application to use the debug multithread-specific and DLL-specific version of the run-time library
			"/MDd"
		)
	}
	else
	{
		$Flags += @(
			"/D NDEBUG"
			# Maximize Speed
			"O2"
			# Allows the compiler to expand any function not explicitly marked for no inlining
			"/Ob2"
			# Enable string pooling
			"/GF"
			# Causes the application to use the multithread-specific and DLL-specific version of the run-time library.
			# Defines _MT and _DLL and causes the compiler to place the library name MSVCRT.lib into the .obj file.
			"/MD"
		)
	}

	if ($Platform -eq "x64")
	{
		$Flags += @(
			# Enables the use of Intel Advanced Vector Extensions 2 instructions
			"/arch:AVX2"
		)

		if (!$FromVS)
		{
			Invoke-Environment "$VsInstallPath\VC\Auxiliary\Build\vcvars64.bat"
		}
	}
	else
	{
		$Flags += @(
			# "/arch:SSE2"
			# Enables the use of Intel Advanced Vector Extensions 2 instructions
			"/arch:AVX2"
		)

		if (!$FromVS)
		{
			Invoke-Environment "$VsInstallPath\VC\Auxiliary\Build\vcvars32.bat"
		}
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
}
elseif ($IsLinux)
{
	# TODO g++ compiler flags not fully implemented
	$Compiler = "g++"

	$Flags = @(
		"-c"
		"-S"
		"-Wall"
		"-std=c++20"
	)

	if ($Configuration -eq "Debug")
	{
		$Flags += @(
			"-g3"
		)
	}
	else
	{
		$Flags += @(
			"-g0"
		)
	}
}

if (![string]::IsNullOrEmpty($FileName))
{
	[System.IO.FileInfo] $FileInfo = $FileName

	if ($FileInfo.Extension.Length -lt 2)
	{
		Write-Verbose -Message "Adding *.cpp extension to '$FileName' file"
		$FileName = $FileName.TrimEnd(".")
		$FileName += ".cpp"
		$FileInfo = $FileName
	}

	if (!$FileInfo.Exists)
	{
		Write-Error -Category ObjectNotFound "The specified source file does not exist '$($FileInfo.FullName)'"
		exit -4
	}

	$BaseName = $FileInfo.BaseName

	if ($IsWindows)
	{
		# /Fo object file
		# /Fa Listing file
		[string] $Arguments = "/Fo`"$Intermediate\$BaseName.obj`" /Fa`"$Intermediate\$BaseName.asm`" $Flags `"$($FileInfo.FullName)`""
	}
	elseif ($IsLinux)
	{
		Write-Information -MessageData $FileInfo.Name
		[string] $Arguments = "$Flags $($FileInfo.FullName)"
	}

	Write-Verbose -Message "[$($MyInvocation.InvocationName)] $Compiler $Arguments"
	$ErrorStatus = Invoke-Process -Path $Compiler -WorkingDirectory $Intermediate -NoNewWindow -Timeout $CompilerTimeout -ArgumentList $Arguments

	$StopWatch.Stop()

	$TotalSeconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Seconds
	$TotalMiliseconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Milliseconds
	Write-Information -Tags $ThisScript -MessageData "INFO: Compile time: $TotalSeconds seconds and $TotalMiliseconds miliseconds"

	exit [int] $ErrorStatus
}
else
{
	$ErrorStatus = $false
	$CppFiles = Get-ChildItem -Path $ProjectDir -Recurse -Filter "*.cpp" | Select-Object -ExpandProperty FullName

	foreach ($File in $CppFiles)
	{
		[System.IO.FileInfo] $FileInfo = $File
		$BaseName = $FileInfo.BaseName

		if ($IsWindows)
		{
			[string] $Arguments = "/Fo`"$Intermediate\$BaseName.obj`" /Fa`"$Intermediate\$BaseName.asm`" $Flags `"$File`""
		}
		elseif ($IsLinux)
		{
			Write-Information -MessageData "$File.cpp"
			[string] $Arguments = "$Flags $ProjectDir/$File.cpp"
		}

		Write-Verbose -Message "[$($MyInvocation.InvocationName)] Processing file: $BaseName"
		Write-Debug -Message "$Compiler $Arguments"
		$ErrorStatus = (Invoke-Process $Compiler -WorkingDirectory $Intermediate -NoNewWindow -Timeout $CompilerTimeout -ArgumentList $Arguments) -or $ErrorStatus
	}

	$StopWatch.Stop()

	$TotalSeconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Seconds
	$TotalMiliseconds = $StopWatch.Elapsed | Select-Object -ExpandProperty Milliseconds
	Write-Information -Tags $ThisScript -MessageData "INFO: Compile time: $TotalSeconds seconds and $TotalMiliseconds miliseconds"

	exit [int] $ErrorStatus
}
