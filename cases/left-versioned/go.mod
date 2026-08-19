module example.com/fixture/leftversioned

go 1.21

require (
	example.com/floating v1.0.0
	example.com/pinned v2.0.0
)

// A replace with a version on the LEFT applies only to that exact version.
// Parse-only by design: example.com/* does not resolve, so nothing here is dynamic.

// Matches the require exactly -> must stamp Local, file:./vendor-pinned.
replace example.com/pinned v2.0.0 => ./vendor-pinned

// Requires v1.0.0 but the replace targets v2.0.0 -> must NOT stamp.
// The name-only fallback is correct only for the version-less replace form.
replace example.com/floating v2.0.0 => ./vendor-floating
