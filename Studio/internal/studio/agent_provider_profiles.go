package studio

// agentProviderProfile defines the managed gateway default options and vision
// model allowed for each provider. Return fresh maps for request-local fields.
func agentProviderProfile(provider string) (map[string]any, map[string]any) {
	base := map[string]any{
		"contextWindow": 128000,
		"temperature":   0.1,
		"maxTokens":     8192,
		"customOptions": map[string]any{
			"auxiliaryOptions": map[string]any{
				"max_tokens":       8192,
				"reasoning_effort": nil,
				"thinking":         map[string]string{"type": "disabled"},
			},
		},
	}
	var vision map[string]any
	switch provider {
	case "deepseek":
		base["contextWindow"] = 1000000
		base["maxTokens"] = 64000
		vision = map[string]any{"provider": "deepseek", "model": "deepseek-flash"}
	case "zai":
		vision = map[string]any{"provider": "glm-coding-cn", "model": "glm-5.3-flash"}
	case "openai":
		base["customOptions"] = map[string]any{
			"auxiliaryOptions": map[string]any{
				"max_tokens":            nil,
				"max_completion_tokens": 8192,
				"reasoning_effort":      "none",
			},
		}
	}
	return base, vision
}
