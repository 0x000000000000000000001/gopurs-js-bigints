module Test.Main where

import Prelude

import Data.Int (base36)
import Data.Maybe (Maybe(..))
import Data.Number (infinity, nan)
import Effect (Effect)
import Effect.Console (log)
import JS.BigInt
  ( BigInt
  , Parity(..)
  , and
  , asIntN
  , asUintN
  , binary
  , decimal
  , even
  , fromInt
  , fromNumber
  , fromString
  , fromStringAs
  , fromTLInt
  , hexadecimal
  , not
  , octal
  , odd
  , or
  , parity
  , pow
  , shl
  , shr
  , toInt
  , toNumber
  , toString
  , toStringAs
  , xor
  )
import Test.Assert (assert, assertEqual)
import Type.Proxy (Proxy(..))

main :: Effect Unit
main = do
  log "Running JS.BigInt tests..."

  -- fromInt / toString / show
  assertEqual { actual: toString (fromInt 0), expected: "0" }
  assertEqual { actual: toString (fromInt 42), expected: "42" }
  assertEqual { actual: toString (fromInt (-42)), expected: "-42" }
  assertEqual { actual: toString (fromInt 2147483647), expected: "2147483647" }
  assertEqual { actual: toString (fromInt (-2147483648)), expected: "-2147483648" }
  assertEqual { actual: show (fromInt (-12345)), expected: "-12345" }

  -- fromString: decimal, huge (> 2^64), prefixes, whitespace, invalid
  assertEqual { actual: fromString "0", expected: Just (fromInt 0) }
  assertEqual { actual: fromString "-0", expected: Just (fromInt 0) }
  assertEqual { actual: fromString "+42", expected: Just (fromInt 42) }
  assertEqual { actual: fromString "-42", expected: Just (fromInt (-42)) }
  assertEqual { actual: fromString "  123  ", expected: Just (fromInt 123) }
  assertEqual { actual: fromString "", expected: Just (fromInt 0) }
  assertEqual { actual: fromString "   ", expected: Just (fromInt 0) }
  assertEqual { actual: map toString (fromString "857981209301293808359384092830482"), expected: Just "857981209301293808359384092830482" }
  assertEqual { actual: map toString (fromString "-99999999999999999999999999999999999999"), expected: Just "-99999999999999999999999999999999999999" }
  assertEqual { actual: fromString "0b101010", expected: Just (fromInt 42) }
  assertEqual { actual: fromString "0B10000000000000000000000000000000", expected: fromString "2147483648" }
  assertEqual { actual: fromString "0o755", expected: Just (fromInt 493) }
  assertEqual { actual: fromString "0O644", expected: Just (fromInt 420) }
  assertEqual { actual: fromString "0xFF", expected: Just (fromInt 255) }
  assertEqual { actual: fromString "0Xff", expected: Just (fromInt 255) }
  assertEqual { actual: map toString (fromString "0xFFFFFFFFFFFFFFFFF"), expected: Just "295147905179352825855" }
  assertEqual { actual: fromString "0755", expected: Just (fromInt 755) }
  assertEqual { actual: fromString "abc", expected: Nothing }
  assertEqual { actual: fromString "1.5", expected: Nothing }
  assertEqual { actual: fromString "1e3", expected: Nothing }
  assertEqual { actual: fromString "-0x10", expected: Nothing }
  assertEqual { actual: fromString "+0x10", expected: Nothing }
  assertEqual { actual: fromString "0x", expected: Nothing }
  assertEqual { actual: fromString "0b", expected: Nothing }
  assertEqual { actual: fromString "0o", expected: Nothing }
  assertEqual { actual: fromString "123n", expected: Nothing }
  assertEqual { actual: fromString "0x1_0", expected: Nothing }
  assertEqual { actual: fromString "-", expected: Nothing }
  assertEqual { actual: fromString "+", expected: Nothing }

  -- fromStringAs & toStringAs
  assertEqual { actual: fromStringAs binary "100", expected: Just (fromInt 4) }
  assertEqual { actual: fromStringAs binary "-101", expected: Just (fromInt (-5)) }
  assertEqual { actual: fromStringAs octal "755", expected: Just (fromInt 493) }
  assertEqual { actual: fromStringAs decimal "123456789012345678901234567890", expected: fromString "123456789012345678901234567890" }
  assertEqual { actual: fromStringAs hexadecimal "ff", expected: Just (fromInt 255) }
  assertEqual { actual: fromStringAs hexadecimal "-FF", expected: Just (fromInt (-255)) }
  assertEqual { actual: fromStringAs base36 "z", expected: Just (fromInt 35) }
  assertEqual { actual: fromStringAs binary "2", expected: Nothing }
  assertEqual { actual: fromStringAs hexadecimal "xyz", expected: Nothing }
  assertEqual { actual: fromStringAs decimal "", expected: Nothing }
  assertEqual { actual: fromStringAs decimal "-", expected: Nothing }

  assertEqual { actual: toStringAs binary (fromInt 42), expected: "101010" }
  assertEqual { actual: toStringAs binary (fromInt (-5)), expected: "-101" }
  assertEqual { actual: toStringAs octal (fromInt 493), expected: "755" }
  assertEqual { actual: toStringAs decimal (fromInt (-123)), expected: "-123" }
  assertEqual { actual: toStringAs hexadecimal (fromInt 255), expected: "ff" }
  assertEqual { actual: toStringAs hexadecimal (fromInt (-255)), expected: "-ff" }
  assertEqual { actual: toStringAs base36 (fromInt 35), expected: "z" }

  -- fromTLInt
  assertEqual { actual: fromTLInt (Proxy :: Proxy 0), expected: fromInt 0 }
  assertEqual { actual: fromTLInt (Proxy :: Proxy 42), expected: fromInt 42 }
  assertEqual { actual: fromTLInt (Proxy :: Proxy (-42)), expected: fromInt (-42) }
  assertEqual { actual: fromTLInt (Proxy :: Proxy 2147483647), expected: fromInt 2147483647 }

  -- fromNumber
  assertEqual { actual: fromNumber 0.0, expected: Just (fromInt 0) }
  assertEqual { actual: fromNumber (-0.0), expected: Just (fromInt 0) }
  assertEqual { actual: fromNumber 42.0, expected: Just (fromInt 42) }
  assertEqual { actual: fromNumber (-42.0), expected: Just (fromInt (-42)) }
  assertEqual { actual: map toString (fromNumber 9007199254740991.0), expected: Just "9007199254740991" }
  assertEqual { actual: map toString (fromNumber (-9007199254740991.0)), expected: Just "-9007199254740991" }
  assertEqual { actual: map toString (fromNumber 1.0e20), expected: Just "100000000000000000000" }
  assertEqual { actual: fromNumber 1.5, expected: Nothing }
  assertEqual { actual: fromNumber (-1.5), expected: Nothing }
  assertEqual { actual: fromNumber 0.1, expected: Nothing }
  assertEqual { actual: fromNumber nan, expected: Nothing }
  assertEqual { actual: fromNumber infinity, expected: Nothing }
  assertEqual { actual: fromNumber (-infinity), expected: Nothing }

  -- toNumber & toInt
  assertEqual { actual: toNumber (fromInt 0), expected: 0.0 }
  assertEqual { actual: toNumber (fromInt 42), expected: 42.0 }
  assertEqual { actual: toNumber (fromInt (-42)), expected: -42.0 }
  assertEqual { actual: map toNumber (fromString "9007199254740991"), expected: Just 9007199254740991.0 }
  assertEqual { actual: toNumber (pow (fromInt 10) (fromInt 309)), expected: infinity }
  assertEqual { actual: toNumber (negate (pow (fromInt 10) (fromInt 309))), expected: -infinity }

  assertEqual { actual: toInt (fromInt 0), expected: Just 0 }
  assertEqual { actual: toInt (fromInt 2147483647), expected: Just 2147483647 }
  assertEqual { actual: toInt (fromInt (-2147483648)), expected: Just (-2147483648) }
  assertEqual { actual: fromString "2147483648" >>= toInt, expected: Nothing }
  assertEqual { actual: fromString "-2147483649" >>= toInt, expected: Nothing }

  -- Eq & Ord
  let huge1 = pow (fromInt 2) (fromInt 100)
  let huge2 = huge1 + one
  assert $ fromInt 10 == fromInt 10
  assert $ fromInt 10 /= fromInt 11
  assert $ huge1 == huge1
  assert $ huge1 /= huge2
  assertEqual { actual: compare (fromInt (-5)) (fromInt 5), expected: LT }
  assertEqual { actual: compare (fromInt 5) (fromInt 5), expected: EQ }
  assertEqual { actual: compare (fromInt 5) (fromInt (-5)), expected: GT }
  assertEqual { actual: compare huge1 huge2, expected: LT }
  assertEqual { actual: compare huge2 huge1, expected: GT }
  assert $ negate huge2 < negate huge1

  -- Semiring, Ring, CommutativeRing
  assertEqual { actual: (zero :: BigInt), expected: fromInt 0 }
  assertEqual { actual: (one :: BigInt), expected: fromInt 1 }
  assertEqual { actual: fromInt 10 + fromInt 20, expected: fromInt 30 }
  assertEqual { actual: fromInt 10 - fromInt 20, expected: fromInt (-10) }
  assertEqual { actual: negate (fromInt 42), expected: fromInt (-42) }
  assertEqual { actual: negate (fromInt (-42)), expected: fromInt 42 }
  assertEqual { actual: fromInt 6 * fromInt 7, expected: fromInt 42 }
  assertEqual { actual: huge1 * huge2, expected: huge2 * huge1 }
  assertEqual
    { actual: map toString (mul <$> fromString "12345678901234567890" <*> fromString "98765432109876543210")
    , expected: Just "1219326311370217952237463801111263526900"
    }

  -- EuclideanRing: div, mod, degree (all sign combinations & div by zero)
  assertEqual { actual: div (fromInt 7) (fromInt 3), expected: fromInt 2 }
  assertEqual { actual: mod (fromInt 7) (fromInt 3), expected: fromInt 1 }
  assertEqual { actual: div (fromInt (-7)) (fromInt 3), expected: fromInt (-3) }
  assertEqual { actual: mod (fromInt (-7)) (fromInt 3), expected: fromInt 2 }
  assertEqual { actual: div (fromInt 7) (fromInt (-3)), expected: fromInt (-2) }
  assertEqual { actual: mod (fromInt 7) (fromInt (-3)), expected: fromInt 1 }
  assertEqual { actual: div (fromInt (-7)) (fromInt (-3)), expected: fromInt 3 }
  assertEqual { actual: mod (fromInt (-7)) (fromInt (-3)), expected: fromInt 2 }
  assertEqual { actual: div (fromInt (-6)) (fromInt 3), expected: fromInt (-2) }
  assertEqual { actual: mod (fromInt (-6)) (fromInt 3), expected: fromInt 0 }
  assertEqual { actual: div (fromInt 5) (fromInt 0), expected: fromInt 0 }
  assertEqual { actual: mod (fromInt 5) (fromInt 0), expected: fromInt 0 }
  assertEqual { actual: div (fromInt 0) (fromInt 0), expected: fromInt 0 }
  assertEqual { actual: mod (fromInt 0) (fromInt 0), expected: fromInt 0 }

  -- EuclideanRing law check on negative and large operands
  let checkEuclid a b = do
        let q = div a b
        let r = mod a b
        assertEqual { actual: q * b + r, expected: a }
        assert $ r >= zero
        assert $ degree r < degree b || r == zero
  checkEuclid (fromInt 7) (fromInt 3)
  checkEuclid (fromInt (-7)) (fromInt 3)
  checkEuclid (fromInt 7) (fromInt (-3))
  checkEuclid (fromInt (-7)) (fromInt (-3))
  checkEuclid huge2 (fromInt 97)
  checkEuclid (negate huge2) (fromInt (-97))

  assertEqual { actual: degree (fromInt 0), expected: 0 }
  assertEqual { actual: degree (fromInt 42), expected: 42 }
  assertEqual { actual: degree (fromInt (-42)), expected: 42 }
  assertEqual { actual: degree huge1, expected: 2147483647 }

  -- pow
  assertEqual { actual: pow (fromInt 2) (fromInt 0), expected: fromInt 1 }
  assertEqual { actual: pow (fromInt 0) (fromInt 0), expected: fromInt 1 }
  assertEqual { actual: pow (fromInt 2) (fromInt 10), expected: fromInt 1024 }
  assertEqual { actual: pow (fromInt (-2)) (fromInt 3), expected: fromInt (-8) }
  assertEqual { actual: pow (fromInt (-2)) (fromInt 4), expected: fromInt 16 }
  assertEqual { actual: pow (fromInt 2) (fromInt (-1)), expected: fromInt 0 }
  assertEqual { actual: toString (pow (fromInt 2) (fromInt 100)), expected: "1267650600228229401496703205376" }

  -- Bitwise ops: and, or, xor, not, shl, shr
  assertEqual { actual: and (fromInt 0xF0) (fromInt 0x3C), expected: fromInt 0x30 }
  assertEqual { actual: or (fromInt 0xF0) (fromInt 0x0F), expected: fromInt 0xFF }
  assertEqual { actual: xor (fromInt 0xF0) (fromInt 0x3C), expected: fromInt 0xCC }
  assertEqual { actual: not (fromInt 0), expected: fromInt (-1) }
  assertEqual { actual: not (fromInt 1), expected: fromInt (-2) }
  assertEqual { actual: not (fromInt (-1)), expected: fromInt 0 }
  assertEqual { actual: not (fromInt 5), expected: fromInt (-6) }
  assertEqual { actual: not (fromInt (-5)), expected: fromInt 4 }
  assertEqual { actual: and (fromInt (-5)) (fromInt (-3)), expected: fromInt (-7) }
  assertEqual { actual: or (fromInt (-5)) (fromInt (-3)), expected: fromInt (-1) }
  assertEqual { actual: xor (fromInt (-5)) (fromInt (-3)), expected: fromInt 6 }

  assertEqual { actual: shl (fromInt 1) (fromInt 0), expected: fromInt 1 }
  assertEqual { actual: shl (fromInt 1) (fromInt 3), expected: fromInt 8 }
  assertEqual { actual: shl (fromInt 1) (fromInt 100), expected: huge1 }
  assertEqual { actual: shl (fromInt 8) (fromInt (-2)), expected: fromInt 2 }
  assertEqual { actual: shl (fromInt (-7)) (fromInt (-1)), expected: fromInt (-4) }
  assertEqual { actual: shr (fromInt 16) (fromInt 2), expected: fromInt 4 }
  assertEqual { actual: shr (fromInt 16) (fromInt (-2)), expected: fromInt 64 }
  assertEqual { actual: shr (fromInt (-7)) (fromInt 1), expected: fromInt (-4) }
  assertEqual { actual: shr (fromInt (-1)) (fromInt 100), expected: fromInt (-1) }
  assertEqual { actual: shr (fromInt 100) (fromInt 1000000), expected: fromInt 0 }
  assertEqual { actual: shr (fromInt (-100)) (fromInt 1000000), expected: fromInt (-1) }

  -- asIntN & asUintN
  assertEqual { actual: asIntN 0 (fromInt 5), expected: fromInt 0 }
  assertEqual { actual: asUintN 0 (fromInt 5), expected: fromInt 0 }
  assertEqual { actual: asIntN 1 (fromInt 0), expected: fromInt 0 }
  assertEqual { actual: asIntN 1 (fromInt 1), expected: fromInt (-1) }
  assertEqual { actual: asUintN 1 (fromInt (-1)), expected: fromInt 1 }
  assertEqual { actual: asIntN 8 (fromInt 127), expected: fromInt 127 }
  assertEqual { actual: asIntN 8 (fromInt 128), expected: fromInt (-128) }
  assertEqual { actual: asIntN 8 (fromInt 255), expected: fromInt (-1) }
  assertEqual { actual: asIntN 8 (fromInt 256), expected: fromInt 0 }
  assertEqual { actual: asIntN 8 (fromInt (-129)), expected: fromInt 127 }
  assertEqual { actual: asUintN 8 (fromInt (-1)), expected: fromInt 255 }
  assertEqual { actual: asUintN 8 (fromInt (-128)), expected: fromInt 128 }
  assertEqual { actual: asUintN 8 (fromInt 256), expected: fromInt 0 }
  assertEqual { actual: asIntN 64 (shl one (fromInt 64) - one), expected: fromInt (-1) }
  assertEqual { actual: toString (asUintN 64 (fromInt (-1))), expected: "18446744073709551615" }
  assertEqual { actual: toString (asIntN 64 (shl one (fromInt 63))), expected: "-9223372036854775808" }
  assertEqual { actual: toString (asIntN 128 (shl one (fromInt 127))), expected: "-170141183460469231731687303715884105728" }

  -- parity, even, odd
  assert $ even (fromInt 0)
  assert $ even (fromInt 2)
  assert $ even (fromInt (-2))
  assert $ even huge1
  assert $ odd (fromInt 1)
  assert $ odd (fromInt (-1))
  assert $ odd huge2
  assertEqual { actual: parity (fromInt 0), expected: Even }
  assertEqual { actual: parity (fromInt 1), expected: Odd }
  assertEqual { actual: parity (fromInt (-3)), expected: Odd }
  assertEqual { actual: parity huge1, expected: Even }
  assertEqual { actual: parity huge2, expected: Odd }

  log "All JS.BigInt tests passed!"
