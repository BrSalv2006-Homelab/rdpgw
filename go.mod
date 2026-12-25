module github.com/bolkedebruin/rdpgw

go 1.27.0

require (
	github.com/andrewheberle/rdpsign v1.1.0
	github.com/bolkedebruin/gokrb5/v8 v8.5.0
	github.com/coreos/go-oidc/v3 v3.22.0
	github.com/fatih/structs v1.1.0
	github.com/go-jose/go-jose/v4 v4.1.8
	github.com/go-viper/mapstructure/v2 v2.4.0
	github.com/google/uuid v1.6.0
	github.com/gorilla/mux v1.8.1
	github.com/gorilla/sessions v1.4.0
	github.com/gorilla/websocket v1.5.3
	github.com/jcmturner/gofork v1.7.6
	github.com/jcmturner/goidentity/v6 v6.0.1
	github.com/knadh/koanf/parsers/yaml v0.1.0
	github.com/knadh/koanf/providers/confmap v0.1.0
	github.com/knadh/koanf/providers/env v0.1.0
	github.com/knadh/koanf/providers/file v1.2.1
	github.com/knadh/koanf/v2 v2.1.0
	github.com/m7913d/go-ntlm v0.0.1
	github.com/msteinert/pam/v2 v2.0.0
	github.com/patrickmn/go-cache v2.1.0+incompatible
	github.com/prometheus/client_golang v1.25.0
	github.com/spf13/afero v1.14.0
	github.com/stretchr/testify v1.12.1
	github.com/thought-machine/go-flags v1.6.3
	golang.org/x/crypto v0.62.0
	golang.org/x/oauth2 v0.37.0
	golang.org/x/sys v0.51.0
	google.golang.org/grpc v1.86.0
	google.golang.org/protobuf v1.36.12
)

require (
	github.com/beorn7/perks v1.0.1 // indirect
	github.com/cespare/xxhash/v2 v2.3.0 // indirect
	github.com/fsnotify/fsnotify v1.9.0 // indirect
	github.com/gorilla/securecookie v1.1.2 // indirect
	github.com/hashicorp/go-uuid v1.0.3 // indirect
	github.com/jcmturner/aescts/v2 v2.0.0 // indirect
	github.com/jcmturner/dnsutils/v2 v2.0.0 // indirect
	github.com/jcmturner/rpc/v2 v2.0.3 // indirect
	github.com/knadh/koanf/maps v0.1.1 // indirect
	github.com/mitchellh/copystructure v1.2.0 // indirect
	github.com/mitchellh/reflectwalk v1.0.2 // indirect
	github.com/munnerz/goautoneg v0.0.0-20191010083416-a7dc8b61c822 // indirect
	github.com/prometheus/client_model v0.6.3 // indirect
	github.com/prometheus/common v0.72.0 // indirect
	github.com/prometheus/procfs v0.22.0 // indirect
	go.yaml.in/yaml/v3 v3.0.5 // indirect
	golang.org/x/net v0.65.0 // indirect
	golang.org/x/text v0.45.0 // indirect
	google.golang.org/genproto/googleapis/rpc v0.0.0-20260921155816-b14227669459 // indirect
	gopkg.in/yaml.v3 v3.0.1 // indirect
)

// Use the fork (branch rdpgw) until these go-ntlm fixes are merged and
// released:
// - https://github.com/m7913d/go-ntlm/pull/2: characters above U+00FF broke
//   NTLM logins with such user names, domains or passwords.
// - https://github.com/m7913d/go-ntlm/pull/4: an empty LM response, as sent
//   by the Windows App, was rejected.
// - https://github.com/m7913d/go-ntlm/pull/6: the CHALLENGE ignored the
//   client's flags and sent DATAGRAM, which the Windows App rejects.
// - Bounds checks in the message parsers (fork only for now).
replace github.com/m7913d/go-ntlm => github.com/bolkedebruin/go-ntlm v0.0.0-20261219162243-3ec67d038925
