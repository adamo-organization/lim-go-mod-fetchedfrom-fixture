package main

import (
	"fmt"

	"github.com/BurntSushi/toml"
	"github.com/adamo-organization/lim-go-mod-fetchedfrom-fixture/helper"
	"github.com/google/uuid"
	"golang.org/x/text/language"
	"rsc.io/quote"
)

func main() {
	id := uuid.New()
	tag, _ := language.Parse("en")
	var cfg struct {
		Name string
	}
	_, _ = toml.Decode("Name = \"fixture\"\n", &cfg)
	fmt.Println(id, tag, cfg.Name, quote.Hello(), helper.Greet())
}
