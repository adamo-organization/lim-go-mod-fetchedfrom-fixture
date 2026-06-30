module github.com/adamo-organization/lim-go-mod-fetchedfrom-fixture

go 1.21

require (
	github.com/BurntSushi/toml v1.3.2
	github.com/adamo-organization/lim-go-mod-fetchedfrom-fixture/helper v0.0.0
	github.com/google/uuid v1.6.0
	golang.org/x/text v0.14.0
	rsc.io/quote v1.5.2
)

require rsc.io/sampler v1.3.0 // indirect

replace github.com/adamo-organization/lim-go-mod-fetchedfrom-fixture/helper => ./helper
