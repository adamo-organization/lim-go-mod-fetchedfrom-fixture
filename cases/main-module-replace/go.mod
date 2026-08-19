module example.com/fixture/mainreplace

go 1.21

require example.com/sharedjob v1.0.0

// The main module declares the replace; ./sub requires the same module without one.
// Go itself would apply this replace to the whole build, but the collector attributes
// per manifest and will not stamp a node that belongs to sub/go.mod. Fail-closed:
// the sub node stays unattributed rather than being attributed from another manifest.
replace example.com/sharedjob => ./vendor-sharedjob
