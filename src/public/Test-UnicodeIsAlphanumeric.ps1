<#
.SYNOPSIS
True if the input is of letters or numbers.

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.Boolean indicating the input is of letters or numbers.

.FUNCTIONALITY
Unicode

.LINK
https://learn.microsoft.com/dotnet/standard/base-types/regular-expression-language-quick-reference

.EXAMPLE
Test-UnicodeIsWord A

True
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
		Codepoint {return $Codepoint -gt [int][char]::MaxValue ? $false : [char]::IsLetterOrDigit($Codepoint)}
		Character {return [char]::IsLetterOrDigit($InputCharacter)}
		String {return $InputString -match '\A\w+\z' -and $InputString -notlike '*_*'}
		Rune {return "$InputRune" -ne '_' -and $InputRune -match '\w'}
	}
}
