<#
.SYNOPSIS
Tests True if the character matches the regular expression \p{N}.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Test-UnicodeIsNumber' -Tag Test-UnicodeIsNumber,Test,UnicodeIsNumber,IsNumber {
	Context 'True if the character matches the regular expression \p{N}.' {
		It "Returns '<Result>' for codepoint '<Codepoint>'" -TestCases @(
			0..0x1FF |ForEach-Object {@{ Codepoint = $_; Result = ([text.rune]$_) -match '\p{N}' }}
		) {
			Param([int]$Codepoint,[bool]$Result)
			Test-UnicodeIsNumber -Codepoint $Codepoint |Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Test-UnicodeIsNumber |Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Test-UnicodeIsNumber -InputRune $rune |Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Test-UnicodeIsNumber |Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [char]::MaxValue)
			{
				[char] $char = $Codepoint
				Test-UnicodeIsNumber -InputCharacter $char |Should -BeExactly $Result -Because 'char parameter should work'
				$char |Test-UnicodeIsNumber |Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
	}
	Context 'True if the entire string matches the regular expression \p{N}.' {
		It "Returns false for '<InputString>'" -TestCases @(
			@{ InputString = 'X' }
			@{ InputString = ' x' }
			@{ InputString = 'x' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsNumber -InputString $InputString |Should -BeFalse -Because 'parameter should work'
			$InputString |Test-UnicodeIsNumber |Should -BeFalse -Because 'pipline should work'
		}
		It "Returns true for '<InputString>'" -TestCases @(
			@{ InputString = "12" }
			@{ InputString = "⅓" }
			@{ InputString = "⒛" }
			@{ InputString = "Ⅻ" }
			@{ InputString = "⑳" }
		) {
			Param([string]$InputString)
			Test-UnicodeIsNumber -InputString $InputString |Should -BeTrue -Because 'parameter should work'
			$InputString |Test-UnicodeIsNumber |Should -BeTrue -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
