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
		It "The input '<InputCharacter>' should return block '<BlockName>' ranged '<RangeFrom>'-'<RangeTo>' matching '<BlockMatch>' with ID '<BlockId>'" -TestCases @(
			@{ InputCharacter = 'A'; RangeFrom = 0; RangeTo = 0x7F; BlockName = 'Basic Latin'; BlockMatch = '\p{IsBasicLatin}'; BlockId = 'BasicLatin' }
			@{ InputCharacter = 0x2605; RangeFrom = 0x2600; RangeTo = 0x26FF; BlockName = 'Miscellaneous Symbols'; BlockMatch = '\p{IsMiscellaneousSymbols}'; BlockId = 'MiscellaneousSymbols' }
		) {
			Param([char] $InputCharacter, [int] $RangeFrom, [int] $RangeTo,
				[string] $BlockName, [string] $BlockMatch, [string] $BlockId)
			$result = Get-UnicodeBlock $InputCharacter
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'parameter should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'parameter should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'parameter should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'parameter should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'parameter should work'
			$result = $InputCharacter |Get-UnicodeBlock
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'pipeline should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'pipeline should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'pipeline should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'pipeline should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'pipeline should work'
		}
		It "The input '<InputRune>' should return block '<BlockName>' ranged '<RangeFrom>'-'<RangeTo>' matching '<BlockMatch>' with ID '<BlockId>'" -TestCases @(
			@{ InputRune = [char]'A'; RangeFrom = 0; RangeTo = 0x7F; BlockName = 'Basic Latin'; BlockMatch = '\p{IsBasicLatin}'; BlockId = 'BasicLatin' }
			@{ InputRune = 0x2605; RangeFrom = 0x2600; RangeTo = 0x26FF; BlockName = 'Miscellaneous Symbols'; BlockMatch = '\p{IsMiscellaneousSymbols}'; BlockId = 'MiscellaneousSymbols' }
			@{ InputRune = '😀'.EnumerateRunes() |Select-Object -First 1; RangeFrom = 0x1F600; RangeTo = 0x1F64F; BlockName = 'Emoticons'; BlockMatch = $null; BlockId = 'Emoticons' }
		) {
			Param([text.rune] $InputRune, [int] $RangeFrom, [int] $RangeTo,
				[string] $BlockName, [string] $BlockMatch, [string] $BlockId)
			$result = Get-UnicodeBlock $InputRune
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'parameter should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'parameter should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'parameter should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'parameter should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'parameter should work'
			$result = $InputRune |Get-UnicodeBlock
			$result.RangeFrom |Should -BeExactly $RangeFrom -Because 'pipeline should work'
			$result.RangeTo |Should -BeExactly $RangeTo -Because 'pipeline should work'
			$result.BlockName |Should -BeExactly $BlockName -Because 'pipeline should work'
			$result.BlockMatch |Should -BeExactly $BlockMatch -Because 'pipeline should work'
			$result.BlockId |Should -BeExactly $BlockId -Because 'pipeline should work'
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
