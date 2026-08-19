module example.com/fixture/pathforms

go 1.21

require (
	example.com/absolute v1.0.0
	example.com/dotslash v1.0.0
	example.com/dotdotslash v1.0.0
	example.com/homedir v1.0.0
	example.com/windrive v1.0.0
)

// One manifest per local-path form accepted by GoModReplace.IsLocalPath.
// All five must land FetchedFrom = Local with SourceUrl = "file:" + the path as written.
// Only ./ and ../ are legal for the go tool, so this module is parse-only by design:
// `go mod graph` fails here, which is exactly the point - the static collector has to
// attribute all five without any dynamic resolution.

replace example.com/dotslash => ./vendor-dotslash

replace example.com/dotdotslash => ../shared-lib

replace example.com/absolute => /opt/synthetic/absmod

replace example.com/homedir => ~/synthetic/homemod

replace example.com/windrive => C:\synthetic\winmod
