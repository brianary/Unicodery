<#
.SYNOPSIS
URL-encodes Unicode data.

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.String containing the URL-encoded data.

.FUNCTIONALITY
Unicode

.LINK
https://msdn.microsoft.com/library/system.uri.aspx

.LINK
https://msdn.microsoft.com/library/system.net.webutility.aspx

.LINK
https://msdn.microsoft.com/library/system.web.httputility.aspx

.EXAMPLE
ConvertTo-UnicodeUrl 0x2F

%2F

.EXAMPLE
ConvertTo-UnicodeUrl.ps1 'Question_(character)'

Question_%28character%29
#>

[CmdletBinding()][OutputType([string])] Param(
# The numeric value of a Unicode character.
[Parameter(ParameterSetName='Codepoint',Position=0,Mandatory=$true,ValueFromPipeline=$true)][int] $Codepoint,
# A string of Unicode characters.
[Parameter(ParameterSetName='String',Position=0,Mandatory=$true,ValueFromPipeline=$true)][string] $InputString,
# A Unicode character (within the Basic Multilingual Plane).
[Parameter(ParameterSetName='Character',Position=0,Mandatory=$true,ValueFromPipeline=$true)][char] $InputCharacter,
# A rune containing a Unicode character.
[Parameter(ParameterSetName='Rune',Position=0,Mandatory=$true,ValueFromPipeline=$true)][text.rune] $InputRune,
# The encoding method to use.
[ValidateSet('EscapeDataString','EscapeUriString','UrlEncode','HttpUrlEncode','UrlEncodeUnicode','UrlPathEncode')]
[string] $Method = 'EscapeDataString'
)
Begin
{
	filter ConvertTo-UrlString
	{
		[CmdletBinding()] Param(
		[Parameter(Position=0,Mandatory=$true,ValueFromPipeline=$true)][string] $Value
		)
		switch($Method)
		{
			EscapeDataString {return [uri]::EscapeDataString($Value)}
			EscapeUriString {return [uri]::EscapeUriString($Value)}
			UrlEncode {return [Net.WebUtility]::UrlEncode($Value)}
			HttpUrlEncode {return [Web.HttpUtility]::UrlEncode($Value)}
			UrlEncodeUnicode {return [Web.HttpUtility]::UrlEncodeUnicode($Value)}
			UrlPathEncode {return [Web.HttpUtility]::UrlPathEncode($Value)}
		}
	}
}
Process
{
	switch($PSCmdlet.ParameterSetName)
	{
		Codepoint {return "$([text.rune]$Codepoint)" |ConvertTo-UrlString}
		Character {return "$InputCharacter" |ConvertTo-UrlString}
		String {return $InputString |ConvertTo-UrlString}
		Rune {return "$InputRune" |ConvertTo-UrlString}
	}
}
