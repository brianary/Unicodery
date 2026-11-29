<#
.SYNOPSIS
True if the input is valid in a filename.

.INPUTS
System.Int32 containing a Unicode codepoint value,
System.String of Unicode characters,
System.Char containing a Unicode Basic Multilingual Plane character, or
System.Text.Rune containing a Unicode character.

.OUTPUTS
System.Boolean indicating the input is valid for a filename.

.FUNCTIONALITY
Unicode

.LINK
https://msdn.microsoft.com/library/system.io.path.getinvalidfilenamechars.aspx

.LINK
https://en.wikipedia.org/wiki/Portable_character_set#Portable_filename_character_set

.EXAMPLE
Test-UnicodeIsFileName '>'

False

.EXAMPLE
'README.md' |Test-UnicodeIsFileName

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
[Parameter(ParameterSetName='Rune',Position=0,Mandatory=$true,ValueFromPipeline=$true)][text.rune] $InputRune,
# Indicates that only characters invalid for the current platform should be excluded by default,
# otherwise invalid characters from any platform will be excluded by default (unless overridden).
[switch] $CurrentPlatformOnly,
# A dramatically simplified character set that works with any POSIX-compliant system.
[switch] $PosixPortable
)
Begin
{
	[regex] $posixMatch = '\A[-A-Za-z0-9_.]+\z'
	[char[]] $posixPortableChars = @('A'..'Z')+@('a'..'z')+[char[]]'0123456798._-'
    [char[]] $invalidFileNameChars = $CurrentPlatformOnly ?
		([IO.Path]::GetInvalidFileNameChars()) :
        @(0..0x1F)+[char[]]"`"*/:<>?\|`u{7F}"
	[regex] $badFileMatch = ($CurrentPlatformOnly -and !$IsWindows) ? '\A-' : '\A-|\.\z'
	[string[]] $badFilenames = ($CurrentPlatformOnly -and !$IsWindows) ? @('.','..') :
		@('.','..','CON','PRN','AUX','NUL')+@(0..9 |ForEach-Object {"COM$_","LPT$_"})
}
Process
{
	if($PosixPortable)
	{
		switch($PSCmdlet.ParameterSetName)
		{
			String
			{
				return $InputString -notin $badFilenames -and
					$InputString -notmatch $badFileMatch -and
					$InputString -match $posixMatch
			}
			Character {return $InputCharacter -in $posixPortableChars}
			Rune {return $InputRune.IsBmp ? ([char]$InputRune.Value) -in $posixPortableChars : $false}
			Codepoint {return $Codepoint -gt [int][char]::MaxValue ? $false : ([char]$Codepoint) -in $posixPortableChars }
		}
	}
	switch($PSCmdlet.ParameterSetName)
	{
		String
		{
			return $InputString -notin $badFilenames -and
				$InputString -notmatch $badFileMatch -and
				$InputString.IndexOfAny($invalidFileNameChars) -eq -1
		}
		Character {return $InputCharacter -notin $invalidFileNameChars}
		Rune {return $InputRune.IsBmp ? ([char]$InputRune.Value) -notin $invalidFileNameChars : $true}
		Codepoint {return $Codepoint -gt [int][char]::MaxValue ? $true : ([char]$Codepoint) -notin $invalidFileNameChars }
	}
}
