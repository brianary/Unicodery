<#
.SYNOPSIS
URL-decodes a string.

.INPUTS
System.String containing URL-encoded data.

.OUTPUTS
System.String containing the decoded data.

.FUNCTIONALITY
Unicode

.LINK
https://msdn.microsoft.com/library/system.uri.aspx

.EXAMPLE
ConvertFrom-UnicodeUrl 'Question_%28character%29'

Question_(character)
#>

[CmdletBinding()][OutputType([string])] Param(
# A string of URL-encoded Unicode characters.
[Parameter(ParameterSetName='String',Position=0,Mandatory=$true,ValueFromPipeline=$true)][string] $InputString
)
Process
{
	return [uri]::UnescapeDataString($InputString)
}
