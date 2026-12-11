import std/[unittest, strutils, times]
import ../src/valido
import ../src/valido/utils/tlds

test "private modules stay private":
  # `importFilters` walks src/valido but must not descend into private/.
  when compiles(country_data):
    check false
  else:
    check true
  when compiles(initExtras):
    check false
  else:
    check true

test "isEmail (valid)":
  let emails = ["test@example.com", "test.ab@example.com",
                  "123@example.com", "123.123@example.com",
                  "test@example.xyz", "john-john@domain.dev",
                  "hey+2@example.com"]
  for e in emails:
    check isEmail(e) == true

test "isEmail (invalid)":
  let emails = ["", "text.com", "test@example.xyzz", "1.hey@123.cox",
                "^hey@example.com", "hey+@example.com", "x++@foo.co",
                "test@exam ple.com", "test@-example.com"]
  for e in emails:
    check isEmail(e) == false

test "isDomain (valid)":
  for tld in GetTLDs:
    check isDomain("example." & tld.toLowerAscii) == true

test "isDomain (invalid)":
  check isDomain("sub.example.com") == false # see `isSubDomain`
  check isDomain("exam ple.com") == false
  check isDomain("example.invalid") == false
  check isDomain("-example.com") == false
  check isDomain("") == false

test "isStrongPassword (valid)":
  check isStrongPassword("x6y2C8D@#$(t5Lgg") == true

test "isStrongPassword (invalid)":
  check isStrongPassword("123admin@Admin321") == false

test "isEAN8 (valid)":
  check isEAN8("40123455") == true
  check isEAN8("50123452") == true
  check isEAN8("20166090") == true

test "isEAN8 (invalid)":
  check isEAN8("7654321") == false 

test "isEAN13 (valid)":
  let validEAN13 = [
    "1234567690124",
    "3086126788487",
    "4000000471714",
    "5020650002112",
    "5099750442227",
    "6000931157020",
    "8854740061270",
    "8000000022127",
    "8053469266762",
    "5411786049803",
    "4056489241829",
    "6425262005190",
  ]
  for ea in validEAN13:
    check isEAN(ea) == (true, EAN13)

test "isEAN13 (invalid)":
  let invalidEAN13 = [
    "8053469266761",
    "aa53469266761",
  ]
  for ea in invalidEAN13:
    check isEAN(ea) == (false, InvalidEAN)

test "isJSON (valid)":
  check isJSON("[true]") == true

test "isJSON (invalid)":
  check isJSON("[true, {}") == false

test "isBase32 (valid)":
  check isBase32("JBSWY3DPEBLW64TMMQQQ====") == true
  check isBase32("NZUW2IDJOMQGC53FONXW2ZI=") == true
  check isBase32("NB2HI4DTHIXS6Z3JORUHKYROMNXW2L3POBSW44DFMVYA====") == true

test "isBase32 (invalid)":
  check isBase32("MRI=") == false
  check isBase32("2NEpo7TZRRrLZSi2U") == false

test "isBase58 (valid)":
  check isBase58("2NEpo7TZRRrLZSi2U") == true

test "isBase58 (invalid)":
  check isBase58("NZUW2IDJOMQGC53FONXW2ZI=") == false

test "isBase64 (valid)":
  check isBase64("SGVsbG8gV29ybGQhIE5pbSBpcyBBd2Vzb21lIQ==") == true

test "isPort (valid)":
  check isPort(1000) == true
  check isPort("3000") == true
  check isPort(9933, true) == true

test "isPort (invalid)":
  check isPort("244011") == false
  check isPort(1000, true) == false

test "isIP4 (valid)":
  check isIP4("127.0.0.1", allowLoopback = true) == true
  check isIP4("142.251.32.174") == true
  check isIP4("8.8.8.8") == true
  check isIP4("17.253.144.10") == true

test "isIP4 (invalid)":
  check isIP4("2605:2700:0:3::4713:93e3") == false
  check isIP4("127.0.0.1") == false

test "isIP4Reachable (valid)":
  check isIP4Reachable("142.251.32.174", timeout = 10000) == true

test "isIP6 (valid)":
  check isIP6("2605:2700:0:3::4713:93e3") == true
  check isIP6("2a00:1450:400d:80c::200e") == true

test "isIP6Reachable (invalid)":
  check isIP6Reachable("2605:2700:0:3::4713:93e3") == false

test "isLowercase / isUppercase (valid)":
  check isLowercase("lorem", true) == true
  check isLowercase("lorem ipsum dolor sit amet", true) == true
  check isLowercase("lorem ipsum dolor sit amet 2023", true, true) == true
  
  check isUppercase("LOREM IPSUM DOLOR SIT AMET", true) == true
  check isUppercase("LOREM IPSUM DOLOR SIT AMET 2023", true, true) == true

test "isLowercase / isUppercase (invalid)":
  check isLowercase("lo rem") == false
  check isLowercase("lorem123") == false
  check isLowercase("lorem IPSUM DOLOR SIT AMET", true) == false
  check isUppercase("LOREM ipsum dolor sit amet", true) == false
  check isUppercase("LO REM") == false
  check isLowercase("bro stop with latin") == false

test "isDigits (valid)":
  check isDigits("1234554321") == true
  check isDigits("1234-554-321", '-') == true

test "isDigits (invalid)":
  check isDigits("12345 54321") == false
  check isDigits("1234-554-321") == false
  check isDigits("1234_554", '-') == false

test "isAlpha / isAlphaNumeric (valid)":
  check isAlpha("abcdefgh") == true
  check isAlpha("no more lorem ipsum", true) == true
  check isAlphaNumeric("mystuff2") == true
  check isAlphaNumeric("one 2 3", true) == true

test "isAlpha / isAlphaNumeric (invalid)":
  check isAlpha("123") == false
  check isAlpha("no more spaces") == false
  check isAlphaNumeric("mystuff@example", true) == false
  check isAlphaNumeric("one 2 3") == false

# test "isDigits / isFloat / isBoolean / isRegex (valid)":
#   check isBoolean("true") == true
#   check isFloat("20.99") == true
#   check isHexStr("48656c6c6f20576f726c64") == true
#   check isRegex("(\\w+)=(\\w+)") == true

# test "isDigits / isFloat / isBoolean / isRegex (invalid)":
#   check isBoolean("yeah") == false
#   check isFloat("20,99") == false
#   check isHexStr("48656c6c6 f20576f726c64") == false
#   check isRegex("*") == false

#test "isIBAN":
  # check isIBAN("BE71096123456769")

test "isMD5":
  check isMD5("900150983cd24fb0d6963f7d28e17f72") == true
  check isMD5("900150983cd24fb0d6963f7d28x07f72") == false

test "isPastDate / isDate / isToday / isFutureDate (valid)":
  check isPastDate("2022-01-03") == true
  check isDate("2023-01-05") == true
  check isFutureDate("2030-03-03") == true

  check isPastDate("2022-01-03 14:00", "yyyy-MM-dd hh:mm") == true
  check isDate("2023-01-05 2:30pm", "yyyy-MM-dd h:mtt") == true
  check isFutureDate("2030-03-03 17:00", "yyyy-MM-dd hh:mm") == true

suite "Credit cards":

  test "isCard / Luhn (valid)":
    check isCard("4111111111111111") == true
    check isCard("4101891773067337") == true
    check isCard("3764285348263861") == true

  test "isCard / Luhn (invalid)":
    check isCard("4111111111111112") == false
    check isCard("1234567890123456") == false

  test "isVisa (valid)":
    check isVisa("4111111111111111") == true
    check isVisa("4012888888881881") == true
    check isVisa("4101891773067337") == true

  test "isVisa (invalid)":
    check isVisa("5500005555555559") == false   # MasterCard
    check isVisa("4111111111111112") == false   # bad Luhn

  test "isMasterCard (valid)":
    check isMasterCard("2222400050000009") == true
    check isMasterCard("2222 4000 7000 0005") == true
    check isMasterCard("5577 0000 5577 0004") == true
    check isMasterCard("5500005555555559") == true

  test "isMasterCard (invalid)":
    check isMasterCard("4111111111111111") == false   # Visa
    check isMasterCard("5500005555555558") == false   # bad Luhn
    check isMasterCard("2221009999999999") == false   # out of range

  test "isMaestro (valid)":
    check isMaestro("6759649826438453") == true
    check isMaestro("6304939304310009610") == true  # 19-digit
    check isMaestro("5018000000000009") == true     # 5018 prefix

  test "isMaestro (invalid)":
    check isMaestro("4111111111111111") == false
    check isMaestro("6759649826438452") == false    # bad Luhn

  test "isAmericanExpress / isAMEX (valid)":
    check isAmericanExpress("371449635398431") == true
    check isAmericanExpress("378282246310005") == true
    check isAMEX("340000000000009") == true   # valid 15-digit AMEX (34-prefix)

  test "isAmericanExpress (invalid)":
    check isAmericanExpress("4111111111111111") == false
    check isAmericanExpress("371449635398430") == false  # bad Luhn
    check isAmericanExpress("3764285348263861") == false # 16 digits — not AMEX

  test "isDiscover (valid)":
    check isDiscover("6011111111111117") == true
    check isDiscover("6011000990139424") == true
    check isDiscover("6500000000000002") == true

  test "isDiscover (invalid)":
    check isDiscover("4111111111111111") == false
    check isDiscover("6011111111111118") == false  # bad Luhn

  test "isJCB (valid)":
    check isJCB("3530111333300000") == true
    check isJCB("3566002020360505") == true

  test "isJCB (invalid)":
    check isJCB("4111111111111111") == false
    check isJCB("3530111333300001") == false  # bad Luhn

  test "isDinersClub (valid)":
    check isDinersClub("30569309025904") == true   # Carte Blanche, 14-digit
    check isDinersClub("38520000023237") == true   # International, 14-digit
    check isDinersClub("5400000000000005") == true # North America, 16-digit

  test "isDinersClub (invalid)":
    check isDinersClub("4111111111111111") == false
    check isDinersClub("30569309025903") == false  # bad Luhn

  test "isMir (valid)":
    check isMir("2200000000000004") == true
    check isMir("2201382000000013") == true

  test "isMir (invalid)":
    check isMir("4111111111111111") == false
    check isMir("2205000000000000") == false  # out of range

  test "isChinaUnionPay (valid)":
    check isChinaUnionPay("6221260000000000") == true
    check isChinaUnionPay("6250941006528599") == true

  test "isChinaUnionPay (invalid)":
    check isChinaUnionPay("4111111111111111") == false
    check isChinaUnionPay("6219000000000000") == false  # out of range

test "isYaml (valid)":
  check isYaml("host: localhost\nport: 8080") == true
  check isYaml("- a\n- b\n- c") == true
  check isYaml("key: |\n  literal block\n") == true

test "isYaml (invalid)":
  check isYaml("") == false
  check isYaml("key: : :") == false

test "isYamlStream (valid/invalid)":
  check isYamlStream("a: 1") == true
  check isYamlStream("a: 1\n---\nb: 2") == true
  check isYamlStream("---\na: 1\n---\nb: 2\n") == true
  check isYamlStream("") == false
  check isYamlStream("a: 1\n---\nkey: : :") == false

test "isToml (valid)":
  check isToml("[server]\nhost = \"localhost\"\nport = 8080") == true

test "isToml (invalid)":
  check isToml("") == false
  check isToml("[[[invalid") == false

test "isRegex (valid/invalid)":
  check isRegex("(\\w+)=(\\w+)") == true
  check isRegex("") == false
  check isRegex("*") == false
  check isRegexMatch("(\\w+)=(\\w+)", "a=b") == true
  check isRegexMatch("(\\w+)=(\\w+)", "!!!") == false

test "isColor family (valid)":
  check isColor("red") == true
  check isColor("#ff0000") == true
  check isColor("rgb(255, 0, 0)") == true
  check isColor("oklch(0.7 0.15 180)") == true
  check isColor("transparent") == true
  check isHexColor("#ff0000") == true
  check isHexColor("ff0000") == true
  check isHexColor("#f00") == true
  check isRgb("rgb(255, 0, 0)") == true
  check isRgba("rgba(255, 0, 0, 0.5)") == true
  check isHsl("hsl(0, 100%, 50%)") == true
  check isHsla("hsla(0, 100%, 50%, 0.5)") == true
  check isNamedColor("rebeccapurple") == true
  check isTransparent("transparent") == true
  check isOklch("oklch(0.7 0.15 180)") == true

test "isColor family (invalid)":
  check isColor("notacolor") == false
  check isHexColor("#xyz") == false
  check isRgb("rgba(255, 0, 0, 0.5)") == false
  check isRgba("rgb(255, 0, 0)") == false
  check isNamedColor("#ff0000") == false

test "isUUID on openparser (valid/invalid)":
  check isUUID("550e8400-e29b-41d4-a716-446655440000") == true
  check isUUID("550e8400-e29b-41d4-a716-446655440000", V4) == true
  check isUUID("550e8400e29b41d4a716446655440000") == true
  check isUUID("550e8400-e29b-41d4-a716-446655440000", V1) == false
  check isUUID("not-a-uuid") == false
  check isUUID("550e8400-e29b-41d4-a716-446655440000", strictDashes = true) == true
  check isUUID("550e8400e29b41d4a716446655440000", strictDashes = true) == false
  check isNilUUID("00000000-0000-0000-0000-000000000000") == true
  check isNilUUID("550e8400-e29b-41d4-a716-446655440000") == false

test "isUri family (valid)":
  check isWebUrl("https://user:pass@example.com:8080/path?q=1#frag") == true
  check isGitUri("git://github.com/user/repo.git") == true
  check isFtpUri("ftp://user:pass@example.com:21/files") == true
  check isSshUri("ssh://deploy@192.168.1.1:22/var/www") == true
  check isMailto("mailto:hello@example.com") == true
  check isAndroidUri("android://com.example.app") == true
  check isBitcoinUri("bitcoin:1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa?amount=0.1&label=test") == true
  check isChromeUri("chrome://browser/content/browser.xul") == true
  check isFaceTimeUri("facetime://+19995551234") == true
  check isMarketUri("market://details?id=com.example") == true
  check isMessageUri("message:<1234@example.com>") == true
  check isUri("https://example.com") == true

test "isUri family (invalid)":
  check isWebUrl("http://") == false
  check isChromeUri("chrome://browser/wrong/x") == false
  check isFaceTimeUri("facetime://") == false
  check isUri("notauri") == false
  check isUri("") == false

test "isFileUri":
  check isFileUri("file:///home/user/docs/file.txt") == true
  check isFileUri("file://localhost/etc/hosts") == true
  check isFileUri("file:///C:/path/file.txt") == true
  check isFileUri("file://evil.com/etc/passwd") == false
  check isFileUri("file://") == false
  check isFileUri("/home/user/file.txt") == false

test "isGitUri over http(s)":
  check isGitUri("https://github.com/user/repo.git") == true
  check isGitUri("http://gitlab.com/user/repo.git") == true
  check isGitUri("https://github.com/user/repo") == false
  check isGitUri("https://example.com/") == false

test "getScheme":
  check getScheme("https://example.com") == SchemeURI.Https
  check getScheme("http://example.com") == SchemeURI.Http
  check getScheme("mailto:someone@example.com") == SchemeURI.Mailto
  check getScheme("bitcoin:1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa") == SchemeURI.Bitcoin
  check getScheme("example.com") == SchemeURI.Invalid
  check getScheme("") == SchemeURI.Invalid

test "isBase64 urlSafe":
  check isBase64("a-b_c", urlSafe = true) == true
  check isBase64("SGVsbG8_d29ybGQ", urlSafe = true) == true
  check isBase64("a-b_c", urlSafe = false) == false
  check isBase64("not base64!", urlSafe = true) == false
  check isBase64("SGVsbG8gV29ybGQhIE5pbSBpcyBBd2Vzb21lIQ==") == true

test "isToday":
  check isToday(now().utc().format("yyyy-MM-dd")) == true
  check isToday("2020-01-01") == false
  check isToday("not a date") == false