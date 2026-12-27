<#
.SYNOPSIS
Tests URL-encoding Unicode data.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'ConvertTo-UnicodeUrl' -Tag ConvertTo-UnicodeUrl,ConvertTo,UnicodeUrl {
	Context 'URL-encodes Unicode data.' {
		It "Encodes commonly escaped characters using any method" {
			$common = [char[]]@(0..0x1F)+[char[]]@('"','%','<','>','\','^','`','{','|','}',0x7F) |Out-String -NoNewline
			$escapedCommon = $common.GetEnumerator() |
				ForEach-Object {'%{0:X2}' -f [int]$_} |
				Out-String -NoNewline
			foreach($method in 'EscapeDataString','EscapeUriString','UrlEncode','HttpUrlEncode','UrlEncodeUnicode','UrlPathEncode')
			{
				ConvertTo-UnicodeUrl -InputString $common -Method $method |
					Should -Be $escapedCommon -Because "string parameter should work using $method"
				$common |ConvertTo-UnicodeUrl -Method $method |
					Should -Be $escapedCommon -Because "string pipeline should work using $method"
			}
		}
		It "Escaping 7-bit ASCII string '<InputString>' should round-trip back to the original value" -TestCases @(
			1..100 |ForEach-Object {
				$string = ''
				Get-Random 0x7F -Count (Get-Random -Minimum 1 -Maximum 32) |
					ForEach-Object {$string += [char]$_}
				@{ InputString = $string }
			}
		) {
			Param([string] $InputString)
			foreach($method in 'EscapeDataString','EscapeUriString','UrlEncode','HttpUrlEncode','UrlEncodeUnicode','UrlPathEncode')
			{
				$result = ConvertTo-UnicodeUrl -InputString $InputString -Method $method
				[uri]::UnescapeDataString($result) |
					Should -BeExactly $InputString -Because "param should unescape '$result' ($method)"
				$result = $InputString |ConvertTo-UnicodeUrl -Method $method
				[uri]::UnescapeDataString($result) |
					Should -BeExactly $InputString -Because "pipeline should unescape '$result' ($method)"
			}
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
