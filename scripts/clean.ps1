
<#
.SYNOPSIS
Clean project

.DESCRIPTION
Removes assembler, compiler and linker generated output files

.PARAMETER Configuration
Specifies build configuration, either Debug or Release

.PARAMETER Platform
Specify platform configuration, either x64 or x86

.PARAMETER ProjectDir
Specify path to project directory, which contains one or more assembly files.
Path to project may be relative to repository root directory

.EXAMPLE
PS> .\clean.ps1 Debug x64 C:\dev\HelloWorld HelloWorld

.INPUTS
None. You cannot pipe objects to clean.ps1

.OUTPUTS
None. clean.ps1 does not generate any output

.NOTES
None.
#>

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

Write-Debug -Message "Directory location for the current PowerShell runspace is '$PWD'"
$BuildDir = Resolve-Path -Path $PWD${sep}Build${sep}$Platform${sep}$Configuration -EA Ignore |
Select-Object -ExpandProperty Path

if (![string]::IsNullOrEmpty($BuildDir))
{
	Write-Information -MessageData "CLEAN: Build directory '$BuildDir'"

	if ($IsWindows)
	{
		$Extensions = @(
			".exe"
			".pdb"
		)

		Get-ChildItem -Path $BuildDir | Where-Object {
			$_.Extension -in $Extensions
		} | Remove-Item
	}
	elseif ($IsLinux)
	{
		Get-ChildItem -Path $BuildDir | Remove-Item
	}
}

$Intermediate = Resolve-Path -Path $ProjectDir${sep}Intermediate${sep}$Platform${sep}$Configuration -EA Ignore |
Select-Object -ExpandProperty Path

if (![string]::IsNullOrEmpty($Intermediate))
{
	Write-Information -MessageData "CLEAN: Intermediate directory '$Intermediate'"

	if ($IsWindows)
	{
		$Extensions = @(
			".ilk"
			".pdb"
			".idb"
			".obj"
			".log"
			".lst"
			".asm"
			".manifest"
		)
	}
	elseif ($IsLinux)
	{
		$Extensions = @(
			".o"
			".s"
			".lst"
		)
	}

	Get-ChildItem -Path $Intermediate | Where-Object {
		$_.Extension -in $Extensions
	} | Remove-Item
}
