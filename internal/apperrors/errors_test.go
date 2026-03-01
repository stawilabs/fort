package apperrors_test

import (
	"errors"
	"testing"

	"github.com/antinvestor/stawi-email/internal/apperrors"
	"github.com/stretchr/testify/assert"
)

func TestErrorString(t *testing.T) {
	t.Parallel()
	assert.Equal(t, "[404] not found", apperrors.ErrNotFound.Error())

	withCause := &apperrors.Error{Code: 500, Message: "db failed", Cause: errors.New("conn reset")}
	assert.Contains(t, withCause.Error(), "conn reset")
}

func TestIsRetriable(t *testing.T) {
	t.Parallel()
	assert.True(t, apperrors.ErrInternal.IsRetriable())
	assert.True(t, apperrors.ErrBadGateway.IsRetriable())
	assert.True(t, apperrors.ErrServiceUnavail.IsRetriable())
	assert.False(t, apperrors.ErrBadRequest.IsRetriable())
	assert.False(t, apperrors.ErrNotFound.IsRetriable())
	assert.False(t, apperrors.ErrConflict.IsRetriable())
}

func TestExtend(t *testing.T) {
	t.Parallel()
	extended := apperrors.ErrNotFound.Extend("domain xyz not found")
	assert.Equal(t, 404, extended.Code)
	assert.Contains(t, extended.Error(), "domain xyz not found")
	assert.True(t, errors.Is(extended, apperrors.ErrNotFound))
}

func TestUnwrap(t *testing.T) {
	t.Parallel()
	cause := errors.New("underlying")
	err := &apperrors.Error{Code: 500, Message: "wrapped", Cause: cause}
	assert.ErrorIs(t, err, cause)
}
