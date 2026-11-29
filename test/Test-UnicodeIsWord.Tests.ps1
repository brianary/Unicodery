<#
.SYNOPSIS
Tests True if the character matches the regular expression \w.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Test-UnicodeIsWord' -Tag Test-UnicodeIsWord,Test,UnicodeIsWord,IsWord {
	Context 'True if the character matches the regular expression \w.' {
		It "Returns '<Result>' for codepoint '<Codepoint>'" -TestCases @(
			0..0x1FF |ForEach-Object {@{ Codepoint = $_; Result = ([text.rune]$_) -match '\w' }}
		) {
			Param([int]$Codepoint,[bool]$Result)
			Test-UnicodeIsWord -Codepoint $Codepoint |Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Test-UnicodeIsWord |Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Test-UnicodeIsWord -InputRune $rune |Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Test-UnicodeIsWord |Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [char]::MaxValue)
			{
				[char] $char = $Codepoint
				Test-UnicodeIsWord -InputCharacter $char |Should -BeExactly $Result -Because 'char parameter should work'
				$char |Test-UnicodeIsWord |Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
	}
	Context 'True if the entire string matches the regular expression \w.' {
		It "Returns false for '<InputString>'" -TestCases @(
			@{ InputString = 'not word' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsWord -InputString $InputString |Should -BeFalse -Because 'parameter should work'
			$InputString |Test-UnicodeIsWord |Should -BeFalse -Because 'pipline should work'
		}
		It "Returns true for '<InputString>'" -TestCases @(
			@{ InputString = 'word' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsWord -InputString $InputString |Should -BeTrue -Because 'parameter should work'
			$InputString |Test-UnicodeIsWord |Should -BeTrue -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
