# Valido - A library of string validators and sanitizers
# 
# (c) 2023 George Lemon | MIT License
#          Made by Humans from OpenPeep
#          https://github.com/openpeep/valido

import std/macros
import pkg/openparser/regex

from std/strutils import Whitespace, Letters, Digits, HexDigits,
                        parseFloat, parseHexStr, split, find

# from std/strutils import Whitespace, Letters, Digits,
#                         LowercaseLetters, UppercaseLetters
const
  UppercaseLetters* = {'A'..'Z'}
  LowercaseLetters* = {'a'..'z'}

proc isLowercase*(input: string, withWhitespaces: bool, withNumbers = false): bool =
  ## Determine if given input is in lowercase. Optionally, you can allow
  ## whitespaces and numbers.
  ## TODO ASCII and Unicode support
  if withWhitespaces and withNumbers:
    for c in input:
      if c notin LowercaseLetters + Whitespace + Digits:
        return
    result = true
  elif withWhitespaces:
    for c in input:
      if c notin LowercaseLetters + Whitespace:
        return
    result = true
  elif withNumbers:
    for c in input:
      if c notin LowercaseLetters + Digits: 
        return
    result = true
  else:
    for c in input:
      if c notin LowercaseLetters:
        return
    result = true

proc isLowercase*(input: string): bool =
  ## Determine if given string input is lowercase
  ## TODO ASCII and Unicode support
  for c in input:
    if c notin LowercaseLetters: return
  result = true

proc isUppercase*(input: string, withWhitespaces, withNumbers = false): bool =
  ## Determine if ginve string input is uppercase
  if withWhitespaces and withNumbers:
    for c in input:
      if c notin UppercaseLetters + Whitespace + Digits:
        return
    result = true
  elif withWhitespaces:
    for c in input:
      if c notin UppercaseLetters + Whitespace:
        return
    result = true
  elif withNumbers:
    for c in input:
      if c notin UppercaseLetters + Digits: 
        return
    result = true
  else:
    for c in input:
      if c notin UppercaseLetters:
        return
    result = true

proc isDigits*(input: string): bool =
  for d in input:
    if d notin Digits: return
  result = true

proc isDigits*(input: string, sep: char): bool =
  ## Check if given input contains digits. Allows a separator
  for d in input:
    if d notin Digits + {sep}: return
  result = true

proc isAlpha*(input: string, withWhitespaces = false, ws = Whitespace): bool =
  ## Checks whether or not input string is alphabetical 
  if withWhitespaces:
    for c in input:
      if c notin Letters + ws: return
    return true
  for c in input:
    if c notin Letters: return
  result = true

proc isAlphaNumeric*(input: string, withWhitespaces = false, ws = Whitespace): bool =
  if withWhitespaces:
    for c in input:
      if c notin Letters + Digits + ws: return
    return true
  for c in input:
    if c notin Letters + Digits: return
  result = true

proc isBoolean*(input: string): bool =
  ## Determine if given input is a boolean
  result = input in ["true", "false"]

proc isFloat*(input: string): bool =
  ## Determine if given input is a float number
  try:
    discard parseFloat(input)
    result = true
  except ValueError: discard

proc isInt*(input: string): bool =
  ## Determine if given input is an integer
  for i in input:
    if i notin {'0'..'9'}: return
  result = true

proc isHexStr*(input: string): bool =
  ## Determine if given input is a hex 
  try:
    discard parseHexStr(input)
    result = true
  except ValueError: discard

# proc isRegex*(input: string): bool = 
#   try:
#     discard regex.compile(input)
#     result = true
#   except OpenParserRegexError: discard

proc isNotEmpty*(input: string): bool =
  result = input.len != 0

proc isEmpty*(input: string): bool =
  result = input.len == 0

proc isMin*(input: string, min: int): bool =
  result = input.len >= min

proc isMax*(input: string, max: int): bool =
  result = input.len <= max

proc isBetween*(input: string, minMax: (int, int)): bool =
  result = isMin(input, minMax[0]) and isMax(input, minMax[1])

# ---------------------------------------------------------------------------
# Identifiers: slugs, usernames and case styles
# ---------------------------------------------------------------------------

proc isSlug*(input: string): bool =
  ## Checks if given input is a URL-friendly slug:
  ## lowercase letters, digits and single hyphens,
  ## no leading/trailing or consecutive hyphens.
  if input.len == 0: return
  if input[0] == '-' or input[^1] == '-': return
  var prevHyphen = false
  for c in input:
    if c in {'a'..'z', '0'..'9'}:
      prevHyphen = false
    elif c == '-':
      if prevHyphen: return
      prevHyphen = true
    else: return
  result = true

proc isUsername*(input: string, minLen = 3, maxLen = 30): bool =
  ## Checks if given input is a generic username: letters, digits,
  ## `_`, `.` and `-`. Must start and end with a letter or digit,
  ## with no consecutive symbols. Length defaults to 3..30.
  if input.len < minLen or input.len > maxLen: return
  if input[0] notin Letters + Digits: return
  if input[^1] notin Letters + Digits: return
  var prevSymbol = false
  for c in input:
    if c in Letters + Digits:
      prevSymbol = false
    elif c in {'_', '.', '-'}:
      if prevSymbol: return
      prevSymbol = true
    else: return
  result = true

proc isKebabCase*(input: string): bool =
  ## Checks kebab-case: lowercase alphanumerics
  ## joined by single hyphens (`hello-world-2`).
  if input.len == 0: return
  if input[0] == '-' or input[^1] == '-': return
  var prevHyphen = false
  for c in input:
    if c in {'a'..'z', '0'..'9'}:
      prevHyphen = false
    elif c == '-':
      if prevHyphen: return
      prevHyphen = true
    else: return
  result = true

proc isSnakeCase*(input: string): bool =
  ## Checks snake_case: lowercase alphanumerics
  ## joined by single underscores (`hello_world_2`).
  if input.len == 0: return
  if input[0] == '_' or input[^1] == '_': return
  var prevUnderscore = false
  for c in input:
    if c in {'a'..'z', '0'..'9'}:
      prevUnderscore = false
    elif c == '_':
      if prevUnderscore: return
      prevUnderscore = true
    else: return
  result = true

proc isCamelCase*(input: string): bool =
  ## Checks camelCase: starts lowercase, alphanumeric only,
  ## contains at least one uppercase letter (`helloWorld`).
  if input.len < 2: return
  if input[0] notin {'a'..'z'}: return
  var hasUpper = false
  for c in input:
    if c in {'a'..'z', '0'..'9'}: discard
    elif c in {'A'..'Z'}: hasUpper = true
    else: return
  result = hasUpper

proc isPascalCase*(input: string): bool =
  ## Checks PascalCase: starts uppercase, alphanumeric only,
  ## contains at least one lowercase letter (`HelloWorld`).
  if input.len < 2: return
  if input[0] notin {'A'..'Z'}: return
  var hasLower = false
  for c in input:
    if c in {'A'..'Z', '0'..'9'}: discard
    elif c in {'a'..'z'}: hasLower = true
    else: return
  result = hasLower

# ---------------------------------------------------------------------------
# Numeric strings
# ---------------------------------------------------------------------------

proc isNumeric*(input: string): bool =
  ## Checks if given input is numeric: optional sign followed by
  ## digits with an optional single decimal dot. No exponents
  ## (see `isScientific` / `isFloat`).
  if input.len == 0: return
  var i = 0
  if input[0] in {'+', '-'}:
    if input.len == 1: return
    i = 1
  var seenDigit = false
  var seenDot = false
  while i < input.len:
    let c = input[i]
    if c in Digits:
      seenDigit = true
    elif c == '.':
      if seenDot: return
      seenDot = true
    else: return
    inc i
  result = seenDigit

proc isBinary*(input: string): bool =
  ## Checks if given input is a binary string,
  ## with an optional `0b` / `0B` prefix.
  var s = input
  if s.len >= 2 and s[0] == '0' and s[1] in {'b', 'B'}:
    s = s[2..^1]
  if s.len == 0: return
  for c in s:
    if c notin {'0', '1'}: return
  result = true

proc isOctal*(input: string): bool =
  ## Checks if given input is an octal string,
  ## with an optional `0o` / `0O` prefix.
  var s = input
  if s.len >= 2 and s[0] == '0' and s[1] in {'o', 'O'}:
    s = s[2..^1]
  if s.len == 0: return
  for c in s:
    if c notin {'0'..'7'}: return
  result = true

proc isScientific*(input: string): bool =
  ## Checks if given input is a number in scientific notation
  ## (`1e10`, `1.5E-3`, `-2e+6`).
  if input.len == 0: return
  var hasExp = false
  for c in input:
    if c in {'e', 'E'}:
      hasExp = true
      break
  if not hasExp: return
  try:
    discard parseFloat(input)
    result = true
  except ValueError: discard

proc isExactLength*(input: string, length: int): bool =
  ## Checks if given input has exactly `length` characters.
  result = input.len == length

# ---------------------------------------------------------------------------
# Content checks
# ---------------------------------------------------------------------------

proc isAscii*(input: string): bool =
  ## Checks if given input contains only ASCII characters.
  for c in input:
    if ord(c) > 127: return
  result = true

proc isMultibyte*(input: string): bool =
  ## Checks if given input contains any multibyte (non-ASCII) byte.
  for c in input:
    if ord(c) > 127:
      return true

proc isBlank*(input: string): bool =
  ## Checks if given input is empty or whitespace-only.
  if input.len == 0: return true
  for c in input:
    if c notin Whitespace: return
  result = true

proc isWhitespace*(input: string): bool =
  ## Checks if given input is non-empty and whitespace-only.
  if input.len == 0: return
  for c in input:
    if c notin Whitespace: return
  result = true

# ---------------------------------------------------------------------------
# Hashes and tokens
# ---------------------------------------------------------------------------

proc isBase16*(input: string): bool =
  ## Checks if given input is Base16 (hex charset, any length).
  if input.len == 0: return
  for c in input:
    if c notin HexDigits: return
  result = true

proc isSHA1*(input: string): bool =
  ## Checks if given input is a SHA1 hash (40 hex chars).
  if input.len != 40: return
  for c in input:
    if c notin HexDigits: return
  result = true

proc isSHA256*(input: string): bool =
  ## Checks if given input is a SHA256 hash (64 hex chars).
  if input.len != 64: return
  for c in input:
    if c notin HexDigits: return
  result = true

proc isSHA512*(input: string): bool =
  ## Checks if given input is a SHA512 hash (128 hex chars).
  if input.len != 128: return
  for c in input:
    if c notin HexDigits: return
  result = true

proc isJWT*(input: string): bool =
  ## Checks if given input has JWT shape: three non-empty
  ## base64url segments joined by dots (signature not verified).
  let parts = split(input, '.')
  if parts.len != 3: return
  for p in parts:
    if p.len == 0: return
    for c in p:
      if c notin {'A'..'Z', 'a'..'z', '0'..'9', '-', '_'}: return
  result = true

proc isToken*(input: string, minLength = 16): bool =
  ## Checks if given input looks like an opaque token/CSRF value:
  ## letters, digits, `-` and `_`, at least `minLength` chars.
  if input.len < minLength: return
  for c in input:
    if c notin Letters + Digits + {'-', '_'}: return
  result = true

# ---------------------------------------------------------------------------
# Hosts and contact
# ---------------------------------------------------------------------------

proc isMAC*(input: string): bool =
  ## Checks if given input is a MAC address: six groups of two hex
  ## digits separated by `:` or `-`, or three groups of four hex
  ## digits separated by `.` (Cisco style).
  if input.len == 17:
    let sep = input[2]
    if sep notin {':', '-'}: return
    for i, c in input:
      if i mod 3 == 2:
        if c != sep: return
      elif c notin HexDigits: return
    result = true
  elif input.len == 14:
    for i, c in input:
      if i mod 5 == 4:
        if c != '.': return
      elif c notin HexDigits: return
    result = true

proc isHostname*(input: string): bool =
  ## Checks if given input is a valid hostname (single label like
  ## `localhost` or dotted). Unlike `isDomain`, no TLD check.
  if input.len == 0 or input.len > 253: return
  let labels = split(input, '.')
  for label in labels:
    if label.len == 0 or label.len > 63: return
    if label[0] == '-' or label[^1] == '-': return
    for c in label:
      if c notin Letters + Digits + {'-'}: return
  result = true

proc isPhoneE164*(input: string): bool =
  ## Checks if given input is a plausible E.164 phone number.
  ## Allows spaces, dashes, dots and parentheses, with an
  ## optional leading `+`. Digit count must be 7..15.
  var digits = newStringOfCap(input.len)
  for i, c in input:
    if c in Digits:
      digits.add(c)
    elif c == '+' and i == 0:
      discard
    elif c in {' ', '-', '.', '(', ')'}:
      discard
    else: return
  if digits.len < 7 or digits.len > 15: return
  if digits[0] == '0': return
  result = true

# ---------------------------------------------------------------------------
# Versions
# ---------------------------------------------------------------------------

proc isSemVer*(input: string): bool =
  ## Checks if given input is a semantic version
  ## (`1.2.3`, `1.0.0-alpha`, `2.1.0-rc.1+build.5`).
  if input.len == 0: return
  var core = input
  # strip build metadata
  let plusIdx = core.find('+')
  if plusIdx >= 0:
    let build = core[plusIdx + 1..^1]
    if build.len == 0: return
    for ident in split(build, '.'):
      if ident.len == 0: return
      for c in ident:
        if c notin Letters + Digits + {'-'}: return
    core = core[0..<plusIdx]
  # strip prerelease
  let dashIdx = core.find('-')
  if dashIdx >= 0:
    let pre = core[dashIdx + 1..^1]
    if pre.len == 0: return
    for ident in split(pre, '.'):
      if ident.len == 0: return
      for c in ident:
        if c notin Letters + Digits + {'-'}: return
    core = core[0..<dashIdx]
  let parts = split(core, '.')
  if parts.len != 3: return
  for p in parts:
    if p.len == 0: return
    for c in p:
      if c notin Digits: return
    if p.len > 1 and p[0] == '0': return
  result = true