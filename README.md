# Pass arguments during image build
container build --build-arg VSCODE_COMMIT=2a59476c9bfcb90b3ddc372c36762471b7dfad1c -t opencode_dev_box .

# Launch container machine
container run -d --rm --name opencode_dev_box --cpus 4 --memory 4G --publish 127.0.0.1:2222:22 opencode_dev_box:latest
container run -d --rm --name opencode_dev_box --cpus 4 --memory 4G --publish 127.0.0.1:2222:22 --volume "$(pwd):/workspace" opencode_dev_box:latest

# run bash inside runnign container machine
container exec -it opencode_dev_box /bin/bash

