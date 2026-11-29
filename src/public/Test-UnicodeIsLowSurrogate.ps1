<#
.SYNOPSIS
True if the input is made up of UTF-16 low surrogates (U+DC00-U+DFFF).

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.Boolean indicating the input is made up of UTF-16 low surrogates.

.FUNCTIONALITY
Unicode

.LINK
https://learn.microsoft.com/dotnet/standard/base-types/regular-expression-language-quick-reference

.EXAMPLE
Test-UnicodeIsLowSurrogate A

False
#>

[CmdletBinding()][OutputType([bool])] Param(
# The numeric value of a Unicode character.
[Parameter(ParameterSetName='Codepoint',Position=0,Mandatory=$true,ValueFromPipeline=$true)][int] $Codepoint,
# A string of Unicode characters.
[Parameter(ParameterSetName='String',Position=0,Mandatory=$true,ValueFromPipeline=$true)][string] $InputString,
# A Unicode character (within the Basic Multilingual Plane).
[Parameter(ParameterSetName='Character',Position=0,Mandatory=$true,ValueFromPipeline=$true)][char] $InputCharacter,
# A rune containing a Unicode character.
[Parameter(ParameterSetName='Rune',Position=0,Mandatory=$true,ValueFromPipeline=$true)][text.rune] $InputRune
)
Process
{
	switch($PSCmdlet.ParameterSetName)
	{
		Character {return [char]::IsLowSurrogate($InputCharacter)}
		String {return $InputString -match '\A[\uDC00-\uDFFF]+\z'}
		Rune {return $false}
		Codepoint {return $Codepoint -gt [int][char]::MaxValue ? $false : [char]::IsLowSurrogate($Codepoint)}
	}
}
