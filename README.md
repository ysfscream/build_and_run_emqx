# EMQX Build & Run Script

A convenient automation script for building and running EMQX Enterprise from source.

## Overview

This script automates the complete workflow of cloning, building, and running EMQX Enterprise. It handles branch selection, dependency management, cleanup of previous builds, and graceful restarts.

## Features

- **Automatic Repository Management**: Clones EMQX repository if not present, or updates existing clone
- **Flexible Branch Selection**: Support for CLI arguments, environment variables, or default branch
- **Clean Build Process**: Automatically cleans previous build artifacts before building
- **Graceful Restart**: Stops running EMQX instances before starting new ones
- **Error Handling**: Robust error handling with `set -euo pipefail`
- **Visual Feedback**: Clear emoji-based progress indicators

## Prerequisites

Before running this script, ensure you have the following installed:

- **Git**: For cloning and managing the EMQX repository
- **Erlang/OTP**: Required for building EMQX (version 24.3 or later recommended)
- **Make**: Build tool for compiling EMQX
- **GCC/Clang**: C compiler for native dependencies
- **OpenSSL**: Required for TLS/SSL support

### System Dependencies

**Ubuntu/Debian**:
```bash
sudo apt-get update
sudo apt-get install -y git build-essential erlang openssl libssl-dev
```

**macOS**:
```bash
brew install git erlang openssl make
```

**CentOS/RHEL**:
```bash
sudo yum install -y git gcc gcc-c++ make erlang openssl openssl-devel
```

## Usage

### Copy to Docker Container

To copy the script into a Docker container (e.g., `emqx-build-env`):

```bash
docker cp build_and_run.sh emqx-build-env:/build_and_run.sh
```

Then execute inside the container:

```bash
docker exec emqx-build-env /build_and_run.sh
```

### Basic Usage

Build and run EMQX using the default branch (`release-61`):

```bash
./build_and_run.sh
```

### Specify a Branch

Build from a specific branch:

```bash
./build_and_run.sh master
```

or

```bash
./build_and_run.sh release-50
```

### Using Environment Variable

Set the branch via environment variable:

```bash
export EMQX_BRANCH=release-55
./build_and_run.sh
```

### Branch Selection Priority

The script determines which branch to build in the following order:

1. **Command-line argument** (highest priority)
2. **Environment variable** `EMQX_BRANCH`
3. **Default value** `release-61` (lowest priority)

## What the Script Does

1. **Branch Selection**: Determines which EMQX branch to build
2. **Repository Setup**:
   - Clones EMQX repository if not present
   - Updates existing repository and checks out target branch
3. **Stop Running Instance**: Gracefully stops any running EMQX process
4. **Clean Build**: Removes previous build artifacts with `make clean-all`
5. **Build**: Compiles EMQX Enterprise edition
6. **Start**: Launches the newly built EMQX instance

## Directory Structure

After running the script, you'll have:

```
.
├── build_and_run.sh          # This script
└── emqx/                      # EMQX source repository
    └── _build/
        └── emqx-enterprise/
            └── rel/
                └── emqx/      # Built EMQX installation
```

## Managing EMQX

### Check Status

```bash
./emqx/_build/emqx-enterprise/rel/emqx/bin/emqx status
```

### Stop EMQX

```bash
./emqx/_build/emqx-enterprise/rel/emqx/bin/emqx stop
```

### View Logs

```bash
tail -f ./emqx/_build/emqx-enterprise/rel/emqx/log/emqx.log.*
```

### Access Dashboard

After starting, the EMQX dashboard is typically available at:

- **URL**: http://localhost:18083
- **Default Username**: `admin`
- **Default Password**: `public`

## Troubleshooting

### Build Fails

- Ensure all prerequisites are installed
- Check Erlang version compatibility with the target EMQX branch
- Review build logs for specific error messages

### Port Already in Use

If EMQX fails to start due to port conflicts:

```bash
# Check what's using the port
lsof -i :1883  # MQTT port
lsof -i :18083 # Dashboard port

# Change ports in configuration before building
# Edit emqx/apps/emqx/etc/emqx.conf
```

### Permission Denied

Ensure the script is executable:

```bash
chmod +x build_and_run.sh
```

## Development Workflow

For active development, you might want to:

1. **Keep builds**: Comment out the `make clean-all` line to speed up rebuilds
2. **Debug mode**: Add `export DEBUG=1` before running
3. **Custom configuration**: Edit `emqx/apps/emqx/etc/emqx.conf` before building

## Contributing

Feel free to submit issues or pull requests to improve this automation script.

## License

This script is provided as-is for convenience in building EMQX. Please refer to the [EMQX repository](https://github.com/emqx/emqx) for EMQX licensing information.

## Resources

- [EMQX Official Website](https://www.emqx.com/)
- [EMQX GitHub Repository](https://github.com/emqx/emqx)
- [EMQX Documentation](https://docs.emqx.com/)
