{{/*
Pod securityContext (sheep-dog-main#26). The argument is the UID, also used as the GID: 10001 is the
spring user of the service images, 1001 the artemis user of the Artemis image. fsGroup makes EBS
volumes writable on EKS; kubernetes doesn't apply it to minikube's hostPath volumes, whose
directories are created world-writable instead.
*/}}
{{- define "sheep-dog.podSecurityContext" -}}
runAsNonRoot: true
runAsUser: {{ . }}
runAsGroup: {{ . }}
fsGroup: {{ . }}
fsGroupChangePolicy: OnRootMismatch
seccompProfile:
  type: RuntimeDefault
{{- end }}

{{/*
Container securityContext. The root file system is read-only, so whatever a container writes needs a
volume: /tmp (Tomcat, JVM), /logs, /repo and the Artemis instance directory.
*/}}
{{- define "sheep-dog.containerSecurityContext" -}}
allowPrivilegeEscalation: false
readOnlyRootFilesystem: true
capabilities:
  drop:
    - ALL
{{- end }}
