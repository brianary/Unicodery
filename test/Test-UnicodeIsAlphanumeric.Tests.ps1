<#
.SYNOPSIS
Tests True if the character matches the regular expression \w (excluding underscore).
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Test-UnicodeIsAlphanumeric' -Tag Test-UnicodeIsAlphanumeric,Test,UnicodeIsAlphanumeric,IsAlphanumeric {
	Context 'True if the character matches the regular expression \w.' {
		It "Returns '<Result>' for codepoint '<Codepoint>'" -TestCases @(
			0..0x1FF |ForEach-Object {@{ Codepoint = $_; Result = ([text.rune]$_) -match '\w' -and $_ -ne 0x5F }}
		) {
			Param([int]$Codepoint,[bool]$Result)
			Test-UnicodeIsAlphanumeric -Codepoint $Codepoint |Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Test-UnicodeIsAlphanumeric |Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Test-UnicodeIsAlphanumeric -InputRune $rune |Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Test-UnicodeIsAlphanumeric |Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [char]::MaxValue)
			{
				[char] $char = $Codepoint
				Test-UnicodeIsAlphanumeric -InputCharacter $char |Should -BeExactly $Result -Because 'char parameter should work'
				$char |Test-UnicodeIsAlphanumeric |Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
	}
	Context 'True if the entire string matches the regular expression \w.' {
		It "Returns false for '<InputString>'" -TestCases @(
			@{ InputString = 'not 100% alphanumeric' }
			@{ InputString = 'not_100_alphanumeric' }
			@{ InputString = 'not-100-alphanumeric' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsAlphanumeric -InputString $InputString |Should -BeFalse -Because 'parameter should work'
			$InputString |Test-UnicodeIsAlphanumeric |Should -BeFalse -Because 'pipline should work'
		}
		It "Returns true for '<InputString>'" -TestCases @(
			@{ InputString = 'alphanumeric' }
			@{ InputString = '100Alphanumeric' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsAlphanumeric -InputString $InputString |Should -BeTrue -Because 'parameter should work'
			$InputString |Test-UnicodeIsAlphanumeric |Should -BeTrue -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
