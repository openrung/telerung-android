// SPDX-License-Identifier: MPL-2.0

package sdkcore

import (
	xproxy "golang.org/x/net/proxy"
	"net"
	"testing"
)

func TestTelegramRoutes(t *testing.T) {
	hosts, err := parseHosts([]string{"telegram-dc.invalid"})
	if err != nil {
		t.Fatal(err)
	}
	s := &session{mode: ModeAuto, hosts: hosts}
	for _, host := range []string{"149.154.175.50", "91.108.4.1", "2001:b28:f23d::1"} {
		if s.route(host, 443) != routeDirectFirst {
			t.Errorf("missing DC %s", host)
		}
		s.mode = ModeAlways
		if s.route(host, 443) != routeRelay {
			t.Errorf("relay unavailable for %s", host)
		}
		s.mode = ModeOff
		if s.route(host, 443) != routeDirect {
			t.Errorf("off mode for %s", host)
		}
		s.mode = ModeAuto
	}
	for _, host := range []string{"149.154.176.1", "127.0.0.1", "example.org", "::1", "telegram-dc.invalid", "10.0.0.1"} {
		if s.route(host, 443) != routeDirect {
			t.Errorf("unexpected DC %s", host)
		}
	}
}

// Exercise the binary SOCKS address types sent by tgnet against local fakes.
func TestTelegramSOCKS(t *testing.T) {
	for _, dc := range []string{"149.154.175.50", "2001:b28:f23d::1"} {
		h := newHarness(t)
		h.engine.relayed[dc] = newBackend(t, answering("ok"))
		h.start(ModeAuto, "telegram-dc.invalid")
		p := h.sdk.Proxy()
		d, err := xproxy.SOCKS5("tcp", net.JoinHostPort(p.Host, itoa(p.Port)),
			&xproxy.Auth{User: p.Username, Password: p.Password}, nil)
		if err != nil {
			t.Fatal(err)
		}
		for i := 0; i < 2; i++ {
			conn, err := d.Dial("tcp", net.JoinHostPort(dc, "443"))
			if err != nil {
				t.Fatal(err)
			}
			send(t, conn, []byte("payload"))
			expect(t, conn, "ok")
			conn.Close()
		}
		if h.directDialCount(dc) != 1 {
			t.Fatal("expected one direct attempt before relay use")
		}
	}
}
