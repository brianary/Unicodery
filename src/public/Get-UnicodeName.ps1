<#
.SYNOPSIS
Returns the name of a Unicode code point.

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.String of the Unicode code point name.

.FUNCTIONALITY
Unicode

.LINK
https://www.unicode.org/Public/UCD/latest/ucd/UnicodeData.txt

.EXAMPLE
Get-UnicodeName 32

SPACE
#>

[CmdletBinding()][OutputType([string])] Param(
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
	$cc = ConvertFrom-StringData (Get-Content (Join-Path $PSScriptRoot UnicodeByName.cc.txt) -Raw)
	$name = ConvertFrom-StringData (Get-Content (Get-CachePath UnicodeName.txt) -Raw)
}
Process
{
	switch($PSCmdlet.ParameterSetName)
	{
		Codepoint
		{
			if($Codepoint -ge 0xD800)
			{
				if($Codepoint -lt 0xDB80) {return 'Non Private Use High Surrogate {0:X4}' -f $Codepoint}
				elseif($Codepoint -lt 0xDC00) {return 'Private Use High Surrogate {0:X4}' -f $Codepoint}
				elseif($Codepoint -lt 0xE000) {return 'Low Surrogate {0:X4}' -f $Codepoint}
				elseif($Codepoint -lt 0xF900) {return 'Private Use {0:X4}' -f $Codepoint}
			}
			$hex = '{0:X4}' -f $Codepoint
			return $cc.ContainsKey($hex) ? $cc[$hex] : $name[$hex]
		}
		String {return $InputString.EnumerateRunes() |Get-UnicodeName}
		Character {return [int]$InputCharacter |Get-UnicodeName}
		Rune {return $InputRune.Value |Get-UnicodeName}
	}
}
