<#
.SYNOPSIS
Tests True if the character matches the regular expression \p{Cc}.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Test-UnicodeIsControl' -Tag Test-UnicodeIsControl,Test,UnicodeIsControl,IsControl {
	Context 'True if the character matches the regular expression \p{C}.' {
		It "Returns '<Result>' for codepoint '<Codepoint>'" -TestCases @(
			0..0x1FF |ForEach-Object {@{ Codepoint = $_; Result = ([text.rune]$_) -match '\p{Cc}' }}
		) {
			Param([int]$Codepoint,[bool]$Result)
			Test-UnicodeIsControl -Codepoint $Codepoint |Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Test-UnicodeIsControl |Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Test-UnicodeIsControl -InputRune $rune |Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Test-UnicodeIsControl |Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [char]::MaxValue)
			{
				[char] $char = $Codepoint
				Test-UnicodeIsControl -InputCharacter $char |Should -BeExactly $Result -Because 'char parameter should work'
				$char |Test-UnicodeIsControl |Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
	}
	Context 'True if the entire string matches the regular expression \p{C}.' {
		It "Returns false for '<InputString>'" -TestCases @(
			@{ InputString = 'X' }
			@{ InputString = ' x' }
			@{ InputString = 'x' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsControl -InputString $InputString |Should -BeFalse -Because 'parameter should work'
			$InputString |Test-UnicodeIsControl |Should -BeFalse -Because 'pipline should work'
		}
		It "Returns true for '<InputString>'" -TestCases @(
			@{ InputString = "`0" }
			@{ InputString = "`a" }
			@{ InputString = "`e" }
			@{ InputString = "`n`r`n" }
			@{ InputString = "`t" }
			@{ InputString = "`v`f`b`u{1}`u{2}" }
		) {
			Param([string]$InputString)
			Test-UnicodeIsControl -InputString $InputString |Should -BeTrue -Because 'parameter should work'
			$InputString |Test-UnicodeIsControl |Should -BeTrue -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
