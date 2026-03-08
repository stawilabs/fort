package warmup

import (
	"encoding/json"
	"fmt"
)

// DefaultSchedule is a 30-day warmup schedule with per-ISP daily limits.
// Keys are ISP names (gmail, outlook, yahoo, other), values are daily limits per day.
var DefaultSchedule = map[string][]int64{
	"gmail": {
		20,
		40,
		80,
		160,
		320,
		640,
		1000,
		1500,
		2000,
		3000,
		5000,
		7500,
		10000,
		15000,
		20000,
		30000,
		40000,
		50000,
		60000,
		75000,
		100000,
		125000,
		150000,
		175000,
		200000,
		250000,
		300000,
		400000,
		500000,
		500000,
	},
	"outlook": {
		50,
		100,
		200,
		400,
		800,
		1500,
		2500,
		4000,
		6000,
		8000,
		10000,
		15000,
		20000,
		30000,
		40000,
		50000,
		60000,
		75000,
		100000,
		125000,
		150000,
		200000,
		250000,
		300000,
		400000,
		500000,
		500000,
		500000,
		500000,
		500000,
	},
	"yahoo": {
		50,
		100,
		200,
		400,
		800,
		1500,
		2500,
		4000,
		6000,
		8000,
		10000,
		15000,
		20000,
		30000,
		40000,
		50000,
		60000,
		75000,
		100000,
		125000,
		150000,
		200000,
		250000,
		300000,
		400000,
		500000,
		500000,
		500000,
		500000,
		500000,
	},
	"other": {
		100,
		200,
		500,
		1000,
		2000,
		5000,
		10000,
		15000,
		20000,
		30000,
		50000,
		75000,
		100000,
		150000,
		200000,
		300000,
		400000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
		500000,
	},
}

// ParseSchedule parses a JSON schedule into a map of ISP -> daily limits.
func ParseSchedule(scheduleJSON map[string]any) (map[string][]int64, error) {
	result := make(map[string][]int64)

	for isp, limitsRaw := range scheduleJSON {
		data, err := json.Marshal(limitsRaw)
		if err != nil {
			return nil, fmt.Errorf("marshal %s limits: %w", isp, err)
		}

		var limits []int64
		if unmarshalErr := json.Unmarshal(data, &limits); unmarshalErr != nil {
			return nil, fmt.Errorf("unmarshal %s limits: %w", isp, unmarshalErr)
		}

		result[isp] = limits
	}

	return result, nil
}

// GetDayLimit returns the daily send limit for a given ISP and warmup day.
// If the day exceeds the schedule length, returns the last day's limit.
func GetDayLimit(schedule map[string][]int64, isp string, day int) int64 {
	limits, ok := schedule[isp]
	if !ok {
		limits = schedule["other"]
		if limits == nil {
			return 0
		}
	}

	if day < 0 {
		return 0
	}

	if day >= len(limits) {
		return limits[len(limits)-1]
	}

	return limits[day]
}
