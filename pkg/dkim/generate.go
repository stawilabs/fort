package dkim

import (
	"crypto/rand"
	"crypto/rsa"
	"crypto/x509"
	"encoding/base64"
	"fmt"
	"time"
)

// KeyPair holds the generated DKIM key pair.
type KeyPair struct {
	Selector        string
	PublicKeyBase64 string
	PrivateKeyDER   []byte
}

// GenerateRSA2048 creates a new 2048-bit RSA key pair for DKIM signing.
func GenerateRSA2048() (*KeyPair, error) {
	const keySize = 2048
	privateKey, err := rsa.GenerateKey(rand.Reader, keySize)
	if err != nil {
		return nil, fmt.Errorf("generating RSA key: %w", err)
	}

	pubDER, err := x509.MarshalPKIXPublicKey(&privateKey.PublicKey)
	if err != nil {
		return nil, fmt.Errorf("marshaling public key: %w", err)
	}

	privDER := x509.MarshalPKCS1PrivateKey(privateKey)

	return &KeyPair{
		Selector:        GenerateSelector(),
		PublicKeyBase64: base64.StdEncoding.EncodeToString(pubDER),
		PrivateKeyDER:   privDER,
	}, nil
}

// GenerateSelector creates a DKIM selector based on the current date.
// Format: s20260218 (s + YYYYMMDD).
func GenerateSelector() string {
	return fmt.Sprintf("s%s", time.Now().UTC().Format("20060102"))
}

// FormatDNSName returns the full DKIM DNS record name.
// Format: selector._domainkey.domain.
func FormatDNSName(selector, domain string) string {
	return fmt.Sprintf("%s._domainkey.%s", selector, domain)
}

// FormatDNSValue returns the DKIM DNS TXT record value.
func FormatDNSValue(algorithm, publicKeyBase64 string) string {
	return fmt.Sprintf("v=DKIM1; k=%s; p=%s", algorithm, publicKeyBase64)
}
