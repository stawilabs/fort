package isp

import "strings"

const (
	Gmail   = "gmail"
	Outlook = "outlook"
	Yahoo   = "yahoo"
	Other   = "other"
)

var domainToISP = map[string]string{
	// Google
	"gmail.com":      Gmail,
	"googlemail.com": Gmail,
	"google.com":     Gmail,
	// Microsoft
	"outlook.com":   Outlook,
	"hotmail.com":   Outlook,
	"live.com":      Outlook,
	"msn.com":       Outlook,
	"outlook.co.uk": Outlook,
	"hotmail.co.uk": Outlook,
	// Yahoo / Verizon Media
	"yahoo.com":    Yahoo,
	"ymail.com":    Yahoo,
	"aol.com":      Yahoo,
	"yahoo.co.uk":  Yahoo,
	"yahoo.co.jp":  Yahoo,
	"yahoo.fr":     Yahoo,
	"yahoo.de":     Yahoo,
	"yahoo.com.br": Yahoo,
}

// Classify returns the ISP name for a recipient domain.
// Unknown domains return "other".
func Classify(recipientDomain string) string {
	domain := strings.ToLower(strings.TrimSpace(recipientDomain))
	if isp, ok := domainToISP[domain]; ok {
		return isp
	}
	return Other
}

// All returns all ISP categories used for warmup and reputation.
func All() []string {
	return []string{Gmail, Outlook, Yahoo, Other}
}
