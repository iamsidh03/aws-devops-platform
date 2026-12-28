{{/* Labels on every object */}}
{{- define "app.labels" -}}
{{ include "app.selectorLabels" . }}
app.kubernetes.io/part-of: aws-devops-platform
app.kubernetes.io/managed-by: {{ .root.Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .root.Chart.Name .root.Chart.Version }}
{{- end }}

{{/* Labels used to select pods (must never change after first install) */}}
{{- define "app.selectorLabels" -}}
app.kubernetes.io/name: {{ .name }}
app.kubernetes.io/instance: {{ .root.Release.Name }}
{{- end }}

{{/* Full image reference; fails the install if registry or tag is missing */}}
{{- define "app.image" -}}
{{- $registry := required "image.registry is required" .root.Values.image.registry -}}
{{- $tag := required "image.tag is required" .root.Values.image.tag -}}
{{ printf "%s/%s:%s" $registry .c.image $tag }}
{{- end }}
