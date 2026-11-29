<#
.SYNOPSIS
Returns the Unicode block detail for the input.

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.Management.Automation.PSObject with these properties:
* RangeFrom: The start of the block's range.
* RangeTo: The end of the block's range.
* BlockName: The name of the block.
* BlockMatch: The \p{Is*} character class that will match codepoints from the block.
* BlockId: The shortened name of the block, suitable for use as an identifier.

.FUNCTIONALITY
Unicode

.LINK
https://www.unicode.org/Public/UCD/latest/ucd/Blocks.txt

.EXAMPLE
Get-UnicodeBlock A

RangeFrom  : 0
RangeTo    : 127
BlockName  : Basic Latin
BlockMatch : \p{IsBasicLatin}
BlockId    : BasicLatin
#>

[CmdletBinding()][OutputType([pscustomobject])] Param(
# The numeric value of a Unicode character.
[Parameter(ParameterSetName='Codepoint',Position=0,Mandatory=$true,ValueFromPipeline=$true)][int] $Codepoint,
# A string of Unicode characters.
[Parameter(ParameterSetName='String',Position=0,Mandatory=$true,ValueFromPipeline=$true)][string] $InputString,
# A Unicode character (within the Basic Multilingual Plane).
[Parameter(ParameterSetName='Character',Position=0,Mandatory=$true,ValueFromPipeline=$true)][char] $InputCharacter,
# A rune containing a Unicode character.
[Parameter(ParameterSetName='Rune',Position=0,Mandatory=$true,ValueFromPipeline=$true)][text.rune] $InputRune
)
Begin
{
	Update-UnicodeCache
	$data = Import-Csv (Get-CachePath BlockNames.csv)
	$data |ForEach-Object {
		$_.RangeFrom = [convert]::ToInt32($_.RangeFrom, 16)
		$_.RangeTo   = [convert]::ToInt32($_.RangeTo, 16)
	}
}
Process
{
	switch($PSCmdlet.ParameterSetName)
	{
		Codepoint {return $data |Where-Object RangeTo -ge $Codepoint |Select-Object -First 1}
		String {return $InputString.EnumerateRunes() |Get-UnicodeBlock}
		Character {return Get-UnicodeBlock -Codepoint ([int]$InputCharacter)}
		Rune {return Get-UnicodeBlock -Codepoint $InputRune.Value}
	}
}
