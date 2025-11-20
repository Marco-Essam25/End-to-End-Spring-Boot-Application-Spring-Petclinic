{{- define "petclinic-db-chart.fullname" -}}
{{- if .Values.clusterName -}}
{{ .Values.clusterName | trunc 63 | trimSuffix "-" }}
{{- else -}}
{{ include "petclinic-db-chart.name" . }}
{{- end -}}
{{- end }}

{{- define "petclinic-db-chart.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end }}
