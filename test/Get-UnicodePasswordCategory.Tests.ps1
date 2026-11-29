<#
.SYNOPSIS
Tests Returns the Windows password category of characters.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Get-UnicodePasswordCategory' -Tag Get-UnicodePasswordCategory,Get,UnicodePasswordCategory,PasswordCategory {
	Context 'Provides the category for a character.' {
		It "Returns '<Result>' for '<Codepoint>'" -TestCases @(
			@{ Codepoint = 0x0041; Result = 'Uppercase' }
			@{ Codepoint = 0x005A; Result = 'Uppercase' }
			@{ Codepoint = 0x2CB6; Result = 'Uppercase' }
			@{ Codepoint = 0x210B; Result = 'Uppercase' }
			@{ Codepoint = 0x2C00; Result = 'Uppercase' }
			@{ Codepoint = 0x0030; Result = 'Digit' }
			@{ Codepoint = 0x00B3; Result = 'Digit' }
			@{ Codepoint = 0x0061; Result = 'Lowercase' }
			@{ Codepoint = 0x007A; Result = 'Lowercase' }
			@{ Codepoint = 0x2CBF; Result = 'Lowercase' }
			@{ Codepoint = 0x01BB; Result = 'Caseless' }
			@{ Codepoint = 0x2182; Result = 'Caseless' }
			@{ Codepoint = 0x0025; Result = 'Special' }
			@{ Codepoint = 0x0024; Result = 'Special' }
			@{ Codepoint = 0x0020; Result = 'Special' }
			@{ Codepoint = 0x002A; Result = 'Special' }
			@{ Codepoint = 0x005F; Result = 'Special' }
		) {
			Param([int]$Codepoint,[string]$Result)
			Get-UnicodePasswordCategory -Codepoint $Codepoint |
				Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Get-UnicodePasswordCategory |
				Should -BeExactly $Result -Because 'int pipline should work'
			[text.rune] $rune = $Codepoint
			Get-UnicodePasswordCategory -InputRune $rune |
				Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Get-UnicodePasswordCategory |
				Should -BeExactly $Result -Because 'rune pipline should work'
			if($Codepoint -le [int][char]::MaxValue)
			{
				[char] $char = $Codepoint
				Get-UnicodePasswordCategory -InputCharacter $char |
					Should -BeExactly $Result -Because 'rune parameter should work'
				$char |Get-UnicodePasswordCategory |
					Should -BeExactly $Result -Because 'rune pipline should work'
			}
		}
	}
	Context 'Provides the category for each character in the string.' {
		It "Returns '<Result>' for '<InputString>'" -TestCases @(
			@{ InputString = 'P@ss'; Result = @('Uppercase','Special','Lowercase','Lowercase') }
		) {
			Param([string]$InputString,[string[]]$Result)
			Get-UnicodePasswordCategory -InputString $InputString |Should -BeExactly $Result -Because 'parameter should work'
			$InputString |Get-UnicodePasswordCategory |Should -BeExactly $Result -Because 'pipline should work'
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
