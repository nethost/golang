variable "GOLANG_VERSION" {
  default = "1.27.4"
}

variable "REPOSITORIES" {
  default = [
    "docker.io/nethost/golang",
    "ghcr.io/nethost/golang",
    "quay.io/nethost/golang",
    "registry.cn-shanghai.aliyuncs.com/nethost/golang",
  ]
}

target "default" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "runtime"
  platforms  = ["linux/amd64", "linux/arm64"]
  args       = { GOLANG_VERSION = GOLANG_VERSION }
  tags = flatten([for repo in REPOSITORIES : [
    "${repo}:${GOLANG_VERSION}",
    "${repo}:${regex("^[0-9]+[.][0-9]+", GOLANG_VERSION)}",
  ]])
}
