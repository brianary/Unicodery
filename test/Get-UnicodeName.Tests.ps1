<#
.SYNOPSIS
Tests returning the name of a Unicode code point.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Get-UnicodeName' -Tag Get-UnicodeName,Get,UnicodeName {
	Context 'Returns the name of a Unicode code point.' {
		It "Given code point '<Codepoint>' should return '<Result>'" -TestCases @(
			@{ Codepoint = 0x20; Result = 'SPACE' }
			@{ Codepoint = 0x2D; Result = 'HYPHEN-MINUS' }
			@{ Codepoint = 0x41; Result = 'LATIN CAPITAL LETTER A' }
			@{ Codepoint = 0x1F570; Result = 'MANTELPIECE CLOCK' }
			@{ Codepoint = 0x1F33F; Result = 'HERB' }
		) {
			Param([int]$Codepoint,[string]$Result)
			Get-UnicodeName -Codepoint $Codepoint |
				Should -BeExactly $Result -Because 'int parameter should work'
			$Codepoint |Get-UnicodeName |
				Should -BeExactly $Result -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			Get-UnicodeName -InputRune $rune |
				Should -BeExactly $Result -Because 'rune parameter should work'
			$rune |Get-UnicodeName |
				Should -BeExactly $Result -Because 'rune pipeline should work'
			if($Codepoint -le [int][char]::MaxValue)
			{
				[char] $char = $Codepoint
				Get-UnicodeName -InputCharacter $char |
					Should -BeExactly $Result -Because 'char parameter should work'
				$char |Get-UnicodeName |
					Should -BeExactly $Result -Because 'char pipeline should work'
			}
		}
		It "Given string '<InputString>' should return '<Result>'" -TestCases @(
			@{ InputString = "~+-#@"; Result = 'TILDE', 'PLUS SIGN', 'HYPHEN-MINUS', 'NUMBER SIGN', 'COMMERCIAL AT' }
			@{ InputString = "🍃🥬🍀🍂"; Result = 'LEAF FLUTTERING IN WIND', 'LEAFY GREEN', 'FOUR LEAF CLOVER', 'FALLEN LEAF' }
		) {
			Param([string]$InputString,[string[]]$Result)
			Get-UnicodeName -InputString $InputString |
				Should -BeExactly $Result
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
