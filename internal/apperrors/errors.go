package apperrors

import "fmt"

const (
	clientErrorMinCode = 400
	serverErrorMinCode = 500
	serverErrorMaxCode = 600
	badGatewayCode     = 502
	serviceUnavailCode = 503
	gatewayTimeoutCode = 504
	notFoundCode       = 404
	conflictCode       = 409
	unprocessableCode  = 422
)

// Error codes follow HTTP status conventions.
// 400-499 = client errors (non-retriable)
// 500-599 = server errors (retriable).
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
	return e.Code >= serverErrorMinCode && e.Code < serverErrorMaxCode
}

// Extend creates a new error with the same code but a more specific message.
func (e *Error) Extend(msg string) *Error {
	return &Error{Code: e.Code, Message: msg, Cause: e}
}

// Non-retriable errors (400s).
var (
	ErrBadRequest    = &Error{Code: clientErrorMinCode, Message: "bad request"}
	ErrNotFound      = &Error{Code: notFoundCode, Message: "not found"}
	ErrConflict      = &Error{Code: conflictCode, Message: "conflict"}
	ErrUnprocessable = &Error{Code: unprocessableCode, Message: "unprocessable entity"}
)

// Retriable errors (500s).
var (
	ErrInternal       = &Error{Code: serverErrorMinCode, Message: "internal error"}
	ErrBadGateway     = &Error{Code: badGatewayCode, Message: "bad gateway"}
	ErrServiceUnavail = &Error{Code: serviceUnavailCode, Message: "service unavailable"}
	ErrGatewayTimeout = &Error{Code: gatewayTimeoutCode, Message: "gateway timeout"}
)
