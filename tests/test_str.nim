import std/unittest
import ../src/valido

suite "Identifiers":
  test "isSlug":
    check isSlug("hello-world-123")
    check isSlug("hello")
    check not isSlug("")
    check not isSlug("Hello-World")
    check not isSlug("-hello")
    check not isSlug("hello-")
    check not isSlug("hello--world")
    check not isSlug("hello world")

  test "isUsername":
    check isUsername("john_doe.99")
    check isUsername("abc")
    check not isUsername("ab")
    check not isUsername("-john")
    check not isUsername("john-")
    check not isUsername("john__doe")
    check not isUsername("john doe")
    check isUsername("ab", minLen = 2)

  test "case styles":
    check isKebabCase("hello-world-2")
    check isKebabCase("hello")
    check not isKebabCase("hello--world")
    check not isKebabCase("-hello")
    check not isKebabCase("helloWorld")

    check isSnakeCase("hello_world_2")
    check isSnakeCase("hello")
    check not isSnakeCase("hello__world")
    check not isSnakeCase("_hello")
    check not isSnakeCase("helloWorld")

    check isCamelCase("helloWorld")
    check isCamelCase("helloWorld2")
    check not isCamelCase("hello")
    check not isCamelCase("HelloWorld")
    check not isCamelCase("hello_world")

    check isPascalCase("HelloWorld")
    check not isPascalCase("helloWorld")
    check not isPascalCase("H")
    check not isPascalCase("Hello_World")

suite "Numeric strings":
  test "isNumeric":
    check isNumeric("42")
    check isNumeric("-42.5")
    check isNumeric("+0.5")
    check isNumeric(".5")
    check not isNumeric("")
    check not isNumeric("1e10")
    check not isNumeric("12.34.56")
    check not isNumeric("abc")
    check not isNumeric("+")

  test "isBinary / isOctal":
    check isBinary("1010")
    check isBinary("0b1010")
    check not isBinary("102")
    check not isBinary("")
    check not isBinary("0b")
    check isOctal("755")
    check isOctal("0o755")
    check not isOctal("8")
    check not isOctal("09")
    check not isOctal("")

  test "isScientific":
    check isScientific("1e10")
    check isScientific("1.5E-3")
    check isScientific("-2e+6")
    check not isScientific("42")
    check not isScientific("abc")
    check not isScientific("")

  test "isExactLength":
    check isExactLength("hello", 5)
    check not isExactLength("hello", 4)

suite "Content checks":
  test "isAscii / isMultibyte":
    check isAscii("hello")
    check isAscii("")
    check not isAscii("münchen")
    check isMultibyte("münchen")
    check not isMultibyte("hello")
    check not isMultibyte("")

  test "isBlank / isWhitespace":
    check isBlank("")
    check isBlank("   ")
    check not isBlank("  x ")
    check isWhitespace("   ")
    check not isWhitespace("")
    check not isWhitespace("  x ")

suite "Hashes and tokens":
  test "hashes":
    check isBase16("ff00AB")
    check not isBase16("")
    check not isBase16("xyz")
    check isSHA1("da39a3ee5e6b4b0d3255bfef95601890afd80709")
    check not isSHA1("xyz")
    check isSHA256("e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    check not isSHA256("e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b85")
    check isSHA512("cf83e1357eefb8bdf1542850d66d8007d620e4050b5715dc83f4a921d36ce9ce47d0d13c5d85f2b0ff8318d2877eec2f63b931bd47417a81a538327af927da3e")
    check not isSHA512("short")

  test "isJWT":
    check isJWT("eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0In0.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c")
    check not isJWT("only.two")
    check not isJWT("a.b.c.d")
    check not isJWT("a..c")
    check not isJWT("a.b.c!")

  test "isToken":
    check isToken("aB3_-xYz12345678")
    check not isToken("short")
    check not isToken("has space in token!!")
    check isToken("short", minLength = 5)

suite "Hosts and contact":
  test "isMAC":
    check isMAC("AA:BB:CC:DD:EE:FF")
    check isMAC("aa-bb-cc-dd-ee-ff")
    check isMAC("aabb.ccdd.eeff")
    check not isMAC("AA:BB:CC:DD:EE")
    check not isMAC("GG:BB:CC:DD:EE:FF")
    check not isMAC("AA-BB:CC-DD-EE-FF")

  test "isHostname":
    check isHostname("localhost")
    check isHostname("example.com")
    check isHostname("my-host-1.example-domain.org")
    check not isHostname("")
    check not isHostname("-bad.example.com")
    check not isHostname("bad-.example.com")
    check not isHostname("bad_host.example.com")

  test "isPhoneE164":
    check isPhoneE164("+12015550123")
    check isPhoneE164("+1 (201) 555-0123")
    check isPhoneE164("2015550123")
    check not isPhoneE164("abc")
    check not isPhoneE164("0123456")
    check not isPhoneE164("123")
    check not isPhoneE164("+1234567890123456")

suite "Versions":
  test "isSemVer":
    check isSemVer("1.2.3")
    check isSemVer("0.1.0")
    check isSemVer("1.0.0-alpha")
    check isSemVer("2.1.0-rc.1+build.5")
    check isSemVer("10.20.30+build")
    check not isSemVer("")
    check not isSemVer("1.2")
    check not isSemVer("01.2.3")
    check not isSemVer("1.2.3-")
    check not isSemVer("1.2.3+")
