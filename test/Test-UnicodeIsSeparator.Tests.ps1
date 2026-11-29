<#
.SYNOPSIS
Tests True if the character matches the regular expression \p{Z}.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Test-UnicodeIsSeparator' -Tag Test-UnicodeIsSeparator,Test,UnicodeIsSeparator,IsSeparator {
	Context 'True if the character matches the regular expression \p{Z}.' {
		It "Returns '<Result>' for codepoint '<Codepoint>'" -TestCases @(
			0..0x1FF |ForEach-Object {@{ Codepoint = $_; Result = ([text.rune]$_) -match '\p{Z}' }}
		) {
			Param([int]$Codepoint,[bool]$Result)
			Test-UnicodeIsSeparator -Codepoint $Codepoint |Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Test-UnicodeIsSeparator |Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Test-UnicodeIsSeparator -InputRune $rune |Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Test-UnicodeIsSeparator |Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [char]::MaxValue)
			{
				[char] $char = $Codepoint
				Test-UnicodeIsSeparator -InputCharacter $char |Should -BeExactly $Result -Because 'char parameter should work'
				$char |Test-UnicodeIsSeparator |Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
	}
	Context 'True if the entire string matches the regular expression \p{Z}.' {
		It "Returns false for '<InputString>'" -TestCases @(
			@{ InputString = ".," }
			@{ InputString = "-" }
			@{ InputString = "`t`n" }
			@{ InputString = "`t `n" }
		) {
			Param([string]$InputString)
			Test-UnicodeIsSeparator -InputString $InputString |Should -BeFalse -Because 'parameter should work'
			$InputString |Test-UnicodeIsSeparator |Should -BeFalse -Because 'pipline should work'
		}
		It "Returns true for '<InputString>'" -TestCases @(
			@{ InputString = "$([char]0xA0)" }
			@{ InputString = ' ' }
		) {
			Param([string]$InputString)
			Test-UnicodeIsSeparator -InputString $InputString |Should -BeTrue -Because 'parameter should work'
			$InputString |Test-UnicodeIsSeparator |Should -BeTrue -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
