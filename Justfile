set shell := ["sh", "-eux", "-c"]

image := "paulolieuthier/atomic-desktop-image:latest"
qcow := "output/qcow2/disk.qcow2"

build:
    podman run --rm -it \
        --privileged \
        -v "$PWD:/workspace:z" \
        -w /workspace \
        ghcr.io/blue-build/cli:latest \
        bluebuild build \
        --build-driver podman \
        -vv recipe.yaml

containerfile:
    podman run --rm -it \
        --privileged \
        -v "$PWD:/workspace:z" \
        -w /workspace \
        ghcr.io/blue-build/cli:latest \
        bluebuild generate recipe.yaml

qcow: build
    mkdir -p output
    podman run --rm -it \
        --privileged \
        -v /var/lib/containers/storage:/var/lib/containers/storage \
        -v "$PWD/output:/output:z" \
        quay.io/centos-bootc/bootc-image-builder:latest \
        --type qcow2 \
        {{image}}

run: qcow
    qemu-system-x86_64 \
        -enable-kvm \
        -m 4096 \
        -smp 4 \
        -cpu host \
        -drive file={{qcow}},if=virtio \
        -display gtk

clean:
    rm -rf build
