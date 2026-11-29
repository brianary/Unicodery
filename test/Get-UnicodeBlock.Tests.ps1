<#
.SYNOPSIS
Tests Returns the Unicode block detail for the input.
#>

if(!(&"$PSScriptRoot/../scripts/Test-RelevantTest.ps1")) {return}
BeforeAll {
	Set-StrictMode -Version Latest
	&"$PSScriptRoot/../scripts/Import-ThisModule.ps1"
}
Describe 'Get-UnicodeBlock' -Tag Get-UnicodeBlock,Get,UnicodeBlock {
	Context 'Returns the Unicode block detail for the input.' {
		It "The codepoint '<Codepoint>' should return block '<BlockName>' ranged '<RangeFrom>'-'<RangeTo>' matching '<BlockMatch>' with ID '<BlockId>'" -TestCases @(
			@{ Codepoint = 0x41; RangeFrom = 0; RangeTo = 0x7F; BlockName = 'Basic Latin'; BlockMatch = '\p{IsBasicLatin}'; BlockId = 'BasicLatin' }
			@{ Codepoint = 0x2605; RangeFrom = 0x2600; RangeTo = 0x26FF; BlockName = 'Miscellaneous Symbols'; BlockMatch = '\p{IsMiscellaneousSymbols}'; BlockId = 'MiscellaneousSymbols' }
			@{ Codepoint = 0x1F600; RangeFrom = 0x1F600; RangeTo = 0x1F64F; BlockName = 'Emoticons'; BlockMatch = $null; BlockId = 'Emoticons' }
			@{ Codepoint = 0x1F343; RangeFrom = 0x1F300; RangeTo = 0x1F5FF; BlockName = 'Miscellaneous Symbols and Pictographs'; BlockMatch = $null; BlockId = 'MiscellaneousSymbolsandPictographs' }
		) {
			Param([int] $Codepoint, [int] $RangeFrom, [int] $RangeTo,
				[string] $BlockName, [string] $BlockMatch, [string] $BlockId)
			$result = Get-UnicodeBlock -Codepoint $Codepoint
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'int parameter should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'int parameter should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'int parameter should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'int parameter should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'int parameter should work'
			$result = $Codepoint |Get-UnicodeBlock
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'int pipeline should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'int pipeline should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'int pipeline should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'int pipeline should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'int pipeline should work'
			[text.rune] $rune = $Codepoint
			$result = Get-UnicodeBlock -InputRune $rune
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'rune parameter should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'rune parameter should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'rune parameter should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'rune parameter should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'rune parameter should work'
			$result = $rune |Get-UnicodeBlock
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'rune pipeline should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'rune pipeline should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'rune pipeline should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'rune pipeline should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'rune pipeline should work'
			if($Codepoint -le [int][char]::MaxValue)
			{
				[char] $char = $Codepoint
				$result = Get-UnicodeBlock -InputCharacter $char
				$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'char parameter should work'
				$result.RangeTo |Should -BeExactly $RangeTo -Because 'char parameter should work'
				$result.BlockName |Should -BeExactly $BlockName -Because 'char parameter should work'
				$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'char parameter should work'
				$result.BlockId |Should -BeExactly $BlockId -Because 'char parameter should work'
				$result = $char |Get-UnicodeBlock
				$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'char pipeline should work'
				$result.RangeTo |Should -BeExactly $RangeTo -Because 'char pipeline should work'
				$result.BlockName |Should -BeExactly $BlockName -Because 'char pipeline should work'
				$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'char pipeline should work'
				$result.BlockId |Should -BeExactly $BlockId -Because 'char pipeline should work'
			}
		}
		It "The input '<InputString>' should return expected objects" -TestCases @(
			@{ InputString = 'A★'; Expect = @(
				[pscustomobject]@{ RangeFrom = 0; RangeTo = 0x7F; BlockName = 'Basic Latin'; BlockMatch = '\p{IsBasicLatin}'; BlockId = 'BasicLatin' }
				[pscustomobject]@{ RangeFrom = 0x2600; RangeTo = 0x26FF; BlockName = 'Miscellaneous Symbols'; BlockMatch = '\p{IsMiscellaneousSymbols}'; BlockId = 'MiscellaneousSymbols' }
			) }
			@{ InputString = '😀🪨'; Expect = @(
				[pscustomobject]@{ RangeFrom = 0x1F600; RangeTo = 0x1F64F; BlockName = 'Emoticons'; BlockMatch = ''; BlockId = 'Emoticons' }
				[pscustomobject]@{ RangeFrom = 0x1FA70; RangeTo = 0x1FAFF; BlockName = 'Symbols and Pictographs Extended-A'; BlockMatch = ''; BlockId = 'SymbolsandPictographsExtendedA' }
			) }
		) {
			Param([string] $InputString, [pscustomobject[]] $Expect)
			$result = Get-UnicodeBlock $InputString
			for($i = 0; $i -lt $result.Count; $i++)
			{
				$result[$i].RangeFrom |Should -BeExactly $Expect[$i].RangeFrom -Because 'parameter should work'
				$result[$i].RangeTo |Should -BeExactly $Expect[$i].RangeTo -Because 'parameter should work'
				$result[$i].BlockName |Should -BeExactly $Expect[$i].BlockName -Because 'parameter should work'
				$result[$i].BlockMatch |Should -BeExactly $Expect[$i].BlockMatch -Because 'parameter should work'
				$result[$i].BlockId |Should -BeExactly $Expect[$i].BlockId -Because 'parameter should work'
			}
			$result = $InputString |Get-UnicodeBlock
			for($i = 0; $i -lt $result.Count; $i++)
			{
				$result[$i].RangeFrom |Should -BeExactly $Expect[$i].RangeFrom -Because 'pipeline should work'
				$result[$i].RangeTo |Should -BeExactly $Expect[$i].RangeTo -Because 'pipeline should work'
				$result[$i].BlockName |Should -BeExactly $Expect[$i].BlockName -Because 'pipeline should work'
				$result[$i].BlockMatch |Should -BeExactly $Expect[$i].BlockMatch -Because 'pipeline should work'
				$result[$i].BlockId |Should -BeExactly $Expect[$i].BlockId -Because 'pipeline should work'
			}
		}
	}
}
AfterAll {
	&"$PSScriptRoot/../scripts/Remove-ThisModule.ps1"
}
