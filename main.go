package main

import (
	"fmt"
	"math/big"

	"github.com/iden3/go-iden3-crypto/v2/poseidon"
)

func main() {
	hash1, err := poseidon.Hash([]*big.Int{big.NewInt(5), big.NewInt(2)})
	if err != nil {
		panic(err)
	}
	fmt.Println(hash1)

	hash2, err := poseidon.Hash([]*big.Int{big.NewInt(3), big.NewInt(4)})
	if err != nil {
		panic(err)
	}
	fmt.Println(hash2)

	hash3, err := poseidon.Hash([]*big.Int{hash1, hash2})
	if err != nil {
		panic(err)
	}
	fmt.Println(hash3)
}