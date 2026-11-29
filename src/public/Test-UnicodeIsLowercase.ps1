<#
.SYNOPSIS
True if the input is an lowercase letter.

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.Boolean indicating the input is an lowercase letter.

.FUNCTIONALITY
Unicode

.LINK
https://learn.microsoft.com/dotnet/standard/base-types/regular-expression-language-quick-reference

.EXAMPLE
Test-UnicodeIsLowercase A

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
		Codepoint {return [text.rune]::IsLower($Codepoint)}
		Character {return [char]::IsLower($InputCharacter)}
		String {return $InputString -cmatch '\A\p{Ll}+\z'}
		Rune {return $InputRune -cmatch '\p{Ll}'}
	}
}
