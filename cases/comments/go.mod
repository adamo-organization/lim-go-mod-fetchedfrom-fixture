module example.com/fixture/comments

go 1.21

require (
	example.com/commented v1.0.0
	example.com/modrepl v1.0.0
	example.com/trailing v1.0.0
)

// Parse-only by design. Each line below used to break the collector's old
// count-dispatching replace parser in a different way.

// Fully commented out -> must produce NO stamp on example.com/commented, and in
// particular must not invent a dependency named "//".
// replace example.com/commented => ./vendor-commented

// Trailing comment on a local replace -> stamps Local, file:./vendor-trailing.
// The old parser saw 4 tokens and created a phantom dependency named "//" at
// version "vendored while upstream is broken".
replace example.com/trailing => ./vendor-trailing // vendored while upstream is broken

// Trailing comment on a MODULE replace -> the directive must still take effect
// (example.com/fork v9.9.9 replaces example.com/modrepl). The old parser saw an
// inflated token count and ignored the whole line.
replace example.com/modrepl v1.0.0 => example.com/fork v9.9.9 // switched to the fork
