# Fixture image: "scratch" is an empty base image, so the vulnerability scan
# has nothing to find and the test is stable.
FROM scratch
COPY hello.txt /hello.txt

# Never run as root. "scratch" has no user list, so use a numeric ID
# (65532 is the common "nonroot" ID).
USER 65532:65532
