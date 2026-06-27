
<#
.SYNOPSIS
Create intermediate and build directories

.DESCRIPTION
Create intermediate and build directories

.PARAMETER Configuration
Specifies build configuration, either Debug or Release

.PARAMETER Platform
Specify platform configuration, either x64 or x86

.PARAMETER ProjectDir
Specify path to project directory, which contains one or more assembly files.
Path to project may be relative to repository root directory

.EXAMPLE
PS> .\Set-DirStructure.ps1 Debug x64 EXE C:\dev\HelloWorld HelloWorld

.INPUTS
None. You cannot pipe objects to Set-DirStructure.ps1

.OUTPUTS
None. Set-DirStructure.ps1 does not generate any output

.NOTES
None.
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
	[string] $ProjectDir
)

$ErrorActionPreference = "Stop"
$InformationPreference = "Continue"
#$DebugPreference = "Continue"

Write-Debug -Message "[$($MyInvocation.InvocationName)] ParameterSet = $($PSCmdlet.ParameterSetName):$($PSBoundParameters | Out-String)"

# Directory separator
$sep = [System.IO.Path]::DirectorySeparatorChar

# $(ProjectDir) VS environment variable may have trailing backslash
$ProjectDir = $ProjectDir.TrimEnd($sep)

$IntermediatePath = "$ProjectDir${sep}Intermediate${sep}$Platform${sep}$Configuration"
# System.Management.Automation.PathInfo
$Intermediate = Resolve-Path -Path $IntermediatePath -ErrorAction Ignore |
Select-Object -ExpandProperty Path

if ([string]::IsNullOrEmpty($Intermediate))
{
	Write-Information -MessageData "INFO: Creating new intermediate directory '$IntermediatePath'"

	# System.IO.DirectoryInfo
	New-Item -Path $IntermediatePath -ItemType Directory | Out-Null
}

Write-Debug -Message "Directory location for the current PowerShell runspace is '$PWD'"

$BuildDirPath = "$PWD${sep}Build${sep}$Platform${sep}$Configuration"
# System.Management.Automation.PathInfo
$BuildDir = Resolve-Path -Path $BuildDirPath -ErrorAction Ignore |
Select-Object -ExpandProperty Path

if ([string]::IsNullOrEmpty($BuildDir))
{
	Write-Information -MessageData "INFO: Creating new build directory '$BuildDirPath'"

	# System.IO.DirectoryInfo
	New-Item -Path $BuildDirPath -ItemType Directory | Out-Null
}
