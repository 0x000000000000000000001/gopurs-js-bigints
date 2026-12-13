// SPDX-License-Identifier: MIT

package bigints

import (
	"math"
	"math/big"
	"strings"
)

var (
	BiZero      = big.NewInt(0)
	BiOne       = big.NewInt(1)
	maxInt32Big = big.NewInt(math.MaxInt32)
)

func parseJSBigInt(s string) (*big.Int, bool) {
	t := strings.TrimSpace(s)
	if len(t) == 0 {
		return big.NewInt(0), true
	}
	if len(t) >= 2 && t[0] == '0' {
		base := 0
		switch t[1] {
		case 'b', 'B':
			base = 2
		case 'o', 'O':
			base = 8
		case 'x', 'X':
			base = 16
		}
		if base != 0 {
			digits := t[2:]
			if len(digits) == 0 || digits[0] == '+' || digits[0] == '-' {
				return nil, false
			}
			return new(big.Int).SetString(digits, base)
		}
	}
	start := 0
	if t[0] == '+' || t[0] == '-' {
		start = 1
	}
	if start >= len(t) {
		return nil, false
	}
	for i := start; i < len(t); i++ {
		if t[i] < '0' || t[i] > '9' {
			return nil, false
		}
	}
	return new(big.Int).SetString(t, 10)
}

func FromStringImpl(just func(*big.Int) any, nothing any, s string) any {
	n, ok := parseJSBigInt(s)
	if !ok {
		return nothing
	}
	return just(n)
}

func FromStringAsImpl(just func(*big.Int) any, nothing any, radix int64, s string) any {
	if radix < 2 || radix > 36 || len(s) == 0 {
		return nothing
	}
	n, ok := new(big.Int).SetString(s, int(radix))
	if !ok {
		return nothing
	}
	return just(n)
}

func FromInt(n int64) *big.Int {
	return big.NewInt(n)
}

func FromNumberImpl(just func(*big.Int) any, nothing any, n float64) any {
	if math.IsNaN(n) || math.IsInf(n, 0) || math.Trunc(n) != n {
		return nothing
	}
	bi, _ := new(big.Float).SetFloat64(n).Int(nil)
	return just(bi)
}

func FromTypeLevelInt(s string) *big.Int {
	n, ok := new(big.Int).SetString(s, 10)
	if !ok {
		return big.NewInt(0)
	}
	return n
}

func ToNumber(n *big.Int) float64 {
	f, _ := new(big.Float).SetInt(n).Float64()
	return f
}

func BiAdd(x, y *big.Int) *big.Int {
	return new(big.Int).Add(x, y)
}

func BiMul(x, y *big.Int) *big.Int {
	return new(big.Int).Mul(x, y)
}

func BiSub(x, y *big.Int) *big.Int {
	return new(big.Int).Sub(x, y)
}

func BiMod(x, y *big.Int) *big.Int {
	if y.Sign() == 0 {
		return big.NewInt(0)
	}
	return new(big.Int).Mod(x, y)
}

func BiDiv(x, y *big.Int) *big.Int {
	if y.Sign() == 0 {
		return big.NewInt(0)
	}
	return new(big.Int).Div(x, y)
}

func BiDegree(x *big.Int) int64 {
	abs := new(big.Int).Abs(x)
	if abs.Cmp(maxInt32Big) > 0 {
		return math.MaxInt32
	}
	return abs.Int64()
}

func Pow(x, y *big.Int) *big.Int {
	if y.Sign() < 0 {
		return big.NewInt(0)
	}
	return new(big.Int).Exp(x, y, nil)
}

func Not(x *big.Int) *big.Int {
	return new(big.Int).Not(x)
}

func Or(x, y *big.Int) *big.Int {
	return new(big.Int).Or(x, y)
}

func Xor(x, y *big.Int) *big.Int {
	return new(big.Int).Xor(x, y)
}

func And(x, y *big.Int) *big.Int {
	return new(big.Int).And(x, y)
}

func shiftRight(x, amount *big.Int) *big.Int {
	if x.Sign() == 0 {
		return big.NewInt(0)
	}
	if !amount.IsUint64() || amount.Uint64() >= uint64(x.BitLen()) {
		if x.Sign() < 0 {
			return big.NewInt(-1)
		}
		return big.NewInt(0)
	}
	return new(big.Int).Rsh(x, uint(amount.Uint64()))
}

func shiftLeft(x, amount *big.Int) *big.Int {
	if x.Sign() == 0 || amount.Sign() == 0 {
		return new(big.Int).Set(x)
	}
	return new(big.Int).Lsh(x, uint(amount.Uint64()))
}

func Shl(x, n *big.Int) *big.Int {
	if n.Sign() < 0 {
		return shiftRight(x, new(big.Int).Neg(n))
	}
	return shiftLeft(x, n)
}

func Shr(x, n *big.Int) *big.Int {
	if n.Sign() < 0 {
		return shiftLeft(x, new(big.Int).Neg(n))
	}
	return shiftRight(x, n)
}

func BiEquals(x, y *big.Int) bool {
	return x.Cmp(y) == 0
}

func BiCompare(x, y *big.Int) int64 {
	return int64(x.Cmp(y))
}

func ToString(x *big.Int) string {
	return x.String()
}

func AsUintN(bits int64, n *big.Int) *big.Int {
	if bits <= 0 {
		return big.NewInt(0)
	}
	mask := new(big.Int).Lsh(big.NewInt(1), uint(bits))
	mask.Sub(mask, big.NewInt(1))
	return new(big.Int).And(n, mask)
}

func AsIntN(bits int64, n *big.Int) *big.Int {
	if bits <= 0 {
		return big.NewInt(0)
	}
	u := AsUintN(bits, n)
	if u.Bit(int(bits-1)) == 1 {
		mod := new(big.Int).Lsh(big.NewInt(1), uint(bits))
		u.Sub(u, mod)
	}
	return u
}

func ToStringAs(radix int64, i *big.Int) string {
	if radix < 2 || radix > 36 {
		return ""
	}
	return i.Text(int(radix))
}
