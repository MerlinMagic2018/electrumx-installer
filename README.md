VERY IMPORTANT : 

1 - Run the lightningcash node with txindex=1 , rpcserialversion=0 and rpcworkqueue=1024  !!!

2 - Works on Ubuntu 16.04, 18.04, 22.04 and 24.04 (22.04/24.04 install into
    a virtualenv with the system Python; older releases use Python 3.7)

Otherwise I cannot garantee it will work !






# electrumx-installer
A script to automate the installation of electrumx 🤖

Installing electrumx isn't really straight-forward (yet). You have to install the latest version of Python and various dependencies for
one of the database engines. Then you have to integrate electrumx into your init system.

`electrumx-installer` simplifies this process to running a single command. All that's left to do for you
is to customise the configuration and to start electrumx.

## Usage
This installs electrumx using the default options:

    wget https://raw.githubusercontent.com/MerlinMagic2018/electrumx-installer/master/bootstrap.sh -O - | bash

You can also set some options if you want more control:

| -d --dbdir | Set database directory (default: /db/) |
|------------|----------------------------------------|
| --update   | Update previously installed version    |
| --leveldb  | Use LevelDB instead of RocksDB         |

For example:

    wget https://raw.githubusercontent.com/MerlinMagic2018/electrumx-installer/master/bootstrap.sh -O - | bash -s - -d /media/ssd/electrum-db

     
## Operating System Compatibility

| OS | How Python is provided |
|----|------------------------|
| Ubuntu 24.04 | system Python 3.12, installed into a virtualenv |
| Ubuntu 22.04 | system Python 3.10, installed into a virtualenv |
| Ubuntu 18.04 | Python 3.7 |
| Ubuntu 16.04 | Python 3.6 / Python 3.7 |
| Debian 8 / 9, CentOS 7, Fedora 28 | Python 3.7 via conda (legacy) |

`test/test.sh` installs and then runs an update in the image; `test/test_with_docker.sh`
reports the container's real exit code. Ubuntu 16.04, 18.04, 22.04 and 24.04 are in the
CI matrix (`.travis.yml`).

Note: on Ubuntu 22.04/24.04 the ElectrumX source must be Python 3.10+ compatible
(for example `--electrumx-git-url https://github.com/spesmilo/electrumx`). The
2018-era `electrumx-lnc` tree pins Python 3.6/3.7 and cannot run there.


If you prefer a different operating system that's not listed here, see
[`distributions/README.md`](https://github.com/bauerj/electrumx-installer/blob/master/distributions/README.md) to find out how to add it.
Or open an [issue](https://github.com/bauerj/electrumx-installer/issues/new) if you'd rather not do that yourself.
