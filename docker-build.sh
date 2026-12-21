#!/bin/bash -e

# Version to package: nr_ver from the environment if set (e.g. nr_ver=12.0.36 make rpm),
# otherwise the newest stable 12.0.x release from Maven Central's metadata.
# (The search.maven.org Solr index is stale and ignores the sort, so it is not used.)
if [ -z "$nr_ver" ]; then
    nr_ver=$(curl -Ss --fail https://repo1.maven.org/maven2/org/eclipse/jetty/ee10/jetty-ee10-runner/maven-metadata.xml \
        | grep -oE '<version>12\.0\.[0-9]+</version>' | sed -E 's/<\/?version>//g' | sort -t. -k3,3n | tail -1)
fi

if [ -z "$nr_ver" ]; then
    echo "Could not determine the Jetty Runner version" >&2
    exit 1
fi
echo "Jetty Runner version: $nr_ver"

if curl -I --fail https://packages.gbif.org/el8/rpm/jetty-runner-$nr_ver-1.el8.noarch.rpm &> /dev/null; then
    echo "Version $nr_ver exists already, nothing to do"
    exit 0
fi

CURRENT_DIR="$(cd -P -- "$(dirname -- "$0")" && pwd -P)"

mkdir -p $CURRENT_DIR/{RPMS,SOURCES}
chmod 777 $CURRENT_DIR/{RPMS,SOURCES}

echo
echo "EL8 build using Oracle Linux"
docker pull oraclelinux:8
docker run --rm \
       -e nr_ver=$nr_ver \
       -v $CURRENT_DIR/RPMS:/root/rpmbuild/RPMS/ \
       -v $CURRENT_DIR/SOURCES:/root/rpmbuild/SOURCES/ \
       -v $CURRENT_DIR/SPECS:/root/rpmbuild/SPECS/ \
       oraclelinux:8 \
       "/root/rpmbuild/SPECS/rpm-build.sh"

echo
echo "EL9 build using Oracle Linux"
docker pull oraclelinux:9
docker run --rm \
       -e nr_ver=$nr_ver \
       -v $CURRENT_DIR/RPMS:/root/rpmbuild/RPMS/ \
       -v $CURRENT_DIR/SOURCES:/root/rpmbuild/SOURCES/ \
       -v $CURRENT_DIR/SPECS:/root/rpmbuild/SPECS/ \
       oraclelinux:9 \
       "/root/rpmbuild/SPECS/rpm-build.sh"

chmod 755 $CURRENT_DIR/{RPMS,SOURCES}
