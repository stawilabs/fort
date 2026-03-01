package apperrors

import "fmt"

// Error codes follow HTTP status conventions.
// 400-499 = client errors (non-retriable)
// 500-599 = server errors (retriable)
type Error struct {
	Code    int
	Message string
	Cause   error
}

func (e *Error) Error() string {
	if e.Cause != nil {
		return fmt.Sprintf("[%d] %s: %v", e.Code, e.Message, e.Cause)
	}
	return fmt.Sprintf("[%d] %s", e.Code, e.Message)
}

func (e *Error) Unwrap() error { return e.Cause }

// IsRetriable returns true for 500-level errors.
func (e *Error) IsRetriable() bool {
	return e.Code >= 500 && e.Code < 600 //nolint:mnd // HTTP status ranges
}

// Extend creates a new error with the same code but a more specific message.
func (e *Error) Extend(msg string) *Error {
	return &Error{Code: e.Code, Message: msg, Cause: e}
}

// Non-retriable errors (400s).
var (
	ErrBadRequest    = &Error{Code: 400, Message: "bad request"}            //nolint:mnd // HTTP status
	ErrNotFound      = &Error{Code: 404, Message: "not found"}              //nolint:mnd // HTTP status
	ErrConflict      = &Error{Code: 409, Message: "conflict"}               //nolint:mnd // HTTP status
	ErrUnprocessable = &Error{Code: 422, Message: "unprocessable entity"}   //nolint:mnd // HTTP status
)

// Retriable errors (500s).
var (
	ErrInternal       = &Error{Code: 500, Message: "internal error"}        //nolint:mnd // HTTP status
	ErrBadGateway     = &Error{Code: 502, Message: "bad gateway"}           //nolint:mnd // HTTP status
	ErrServiceUnavail = &Error{Code: 503, Message: "service unavailable"}   //nolint:mnd // HTTP status
	ErrGatewayTimeout = &Error{Code: 504, Message: "gateway timeout"}       //nolint:mnd // HTTP status
)
