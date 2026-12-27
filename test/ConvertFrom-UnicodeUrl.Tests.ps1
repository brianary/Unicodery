<#
.SYNOPSIS
Tests URL-decodes a string.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'ConvertFrom-UnicodeUrl' -Tag ConvertFrom-UnicodeUrl,ConvertFrom,UnicodeUrl {
	Context 'URL-decodes a string.' {
		It "Escaped 7-bit ASCII string '<InputString>' should convert to '<Result>'" -TestCases @(
			1..100 |ForEach-Object {
				$string, $escaped = '', ''
				Get-Random 0x7F -Count (Get-Random -Minimum 1 -Maximum 32) |
					ForEach-Object {$string += [char]$_; $escaped += '%{0:X2}' -f $_}
				@{ InputString = $escaped; Result = $string }
			}
		) {
			Param([string] $InputString, [string] $Result)
			ConvertFrom-UnicodeUrl -InputString $InputString |Should -BeExactly $Result -Because 'param should work'
			$InputString |ConvertFrom-UnicodeUrl |Should -BeExactly $Result -Because 'pipeline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
