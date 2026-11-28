package web

import (
	"fmt"
	"github.com/bolkedebruin/rdpgw/cmd/rdpgw/identity"
	"github.com/gorilla/sessions"
	"log"
	"net/http"
	"os"
	"strings"
)

const (
	rdpGwSession     = "RDPGWSESSION"
	MaxAge           = 120
	identityKey      = "RDPGWID"
	maxSessionLength = 8192
)

var sessionStore sessions.Store

func InitStore(sessionKey []byte, encryptionKey []byte, storeType string, maxLength int) {
	if len(sessionKey) < 32 {
		log.Fatal("Session key too small")
	}
	if len(encryptionKey) < 32 {
		log.Fatal("Session key too small")
	}

	if storeType == "file" {
		log.Println("Filesystem is used as session storage")
		fs := sessions.NewFilesystemStore(os.TempDir(), sessionKey, encryptionKey)

		// set max length
		if maxLength == 0 {
			maxLength = maxSessionLength
		}
		log.Printf("Setting maximum session storage to %d bytes", maxLength)
		fs.MaxLength(maxLength)
		fs.Options.HttpOnly = true
		fs.Options.SameSite = http.SameSiteLaxMode

		sessionStore = fs
	} else {
		log.Println("Cookies are used as session storage")
		cs := sessions.NewCookieStore(sessionKey, encryptionKey)
		cs.Options.HttpOnly = true
		cs.Options.SameSite = http.SameSiteLaxMode
		sessionStore = cs
	}
}

func GetSession(r *http.Request) (*sessions.Session, error) {
	session, err := sessionStore.Get(r, rdpGwSession)
	if err != nil {
		return nil, err
	}
	return session, nil
}

func GetSessionIdentity(r *http.Request) (identity.Identity, error) {
	s, err := GetSession(r)
	if err != nil {
		return nil, err
	}

	idData := s.Values[identityKey]
	if idData == nil {
		return nil, nil
	}
	raw, ok := idData.([]byte)
	if !ok {
		return nil, fmt.Errorf("invalid session identity payload")
	}
	id := identity.NewUser()
	if err := id.Unmarshal(raw); err != nil {
		return nil, err
	}
	return id, nil
}

func SaveSessionIdentity(r *http.Request, w http.ResponseWriter, id identity.Identity) error {
	session, err := GetSession(r)
	if err != nil {
		return err
	}
	session.Options.MaxAge = MaxAge
	session.Options.HttpOnly = true
	session.Options.SameSite = http.SameSiteLaxMode
	if r.TLS != nil || strings.EqualFold(r.Header.Get("X-Forwarded-Proto"), "https") {
		session.Options.Secure = true
	}

	idData, err := id.Marshal()
	if err != nil {
		return err
	}
	session.Values[identityKey] = idData

	return sessionStore.Save(r, w, session)

}
