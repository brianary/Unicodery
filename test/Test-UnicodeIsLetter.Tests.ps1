<#
.SYNOPSIS
Tests True if the character matches the regular expression \p{L}.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Test-UnicodeIsLetter' -Tag Test-UnicodeIsLetter,Test,UnicodeIsLetter,IsLetter {
	Context 'True if the character matches the regular expression \p{L}.' {
		It "Returns '<Result>' for codepoint '<Codepoint>'" -TestCases @(
			0..0x1FF |ForEach-Object {@{ Codepoint = $_; Result = ([text.rune]$_) -match '\p{L}' }}
		) {
			Param([int]$Codepoint,[bool]$Result)
			Test-UnicodeIsLetter -Codepoint $Codepoint |Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Test-UnicodeIsLetter |Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Test-UnicodeIsLetter -InputRune $rune |Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Test-UnicodeIsLetter |Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [char]::MaxValue)
			{
				[char] $char = $Codepoint
				Test-UnicodeIsLetter -InputCharacter $char |Should -BeExactly $Result -Because 'char parameter should work'
				$char |Test-UnicodeIsLetter |Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
	}
	Context 'True if the entire string matches the regular expression \p{L}.' {
		It "Returns false for '<InputString>'" -TestCases @(
			@{ InputString = 'not all letters' }
			@{ InputString = 'not_all_letters' }
			@{ InputString = 'not-all-letters' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsLetter -InputString $InputString |Should -BeFalse -Because 'parameter should work'
			$InputString |Test-UnicodeIsLetter |Should -BeFalse -Because 'pipline should work'
		}
		It "Returns true for '<InputString>'" -TestCases @(
			@{ InputString = 'letters' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsLetter -InputString $InputString |Should -BeTrue -Because 'parameter should work'
			$InputString |Test-UnicodeIsLetter |Should -BeTrue -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
