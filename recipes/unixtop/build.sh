PKG_CODE="SSTtop"
VERSION="3.8beta1"
# Pin to master HEAD (commit 3bcf7f29) which has m_solaris.c +
# Sunstorm fixes that aren't in the v3.8beta1 tag. Update SHA when
# upstream cuts a new tagged release.
COMMIT="3bcf7f291f47"
URL="https://github.com/Sunstorm-Project/unixtop/archive/${COMMIT}.tar.gz"
SHA256="7e286141d21701a2b77db1d72641603bab887c90f3d5cfc51424b0183c7b3132"

build_unixtop() {
    banner "Building: unixtop ${VERSION}"
    local staging_destination="${STAGING}/unixtop"
    # Tarball from a SHA archive extracts to unixtop-${COMMIT_FULL}.
    local source_directory="${WORK}/unixtop-${COMMIT}*"
    rm -rf "$staging_destination" "${WORK}"/unixtop-*

    download "${URL}" "${SOURCES}/unixtop-${VERSION}-${COMMIT}.tar.gz"
    verify_sha256 "${SOURCES}/unixtop-${VERSION}-${COMMIT}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/unixtop-${VERSION}-${COMMIT}.tar.gz"

    # Resolve the actual extracted dir (GitHub adds full SHA to dir name).
    cd "${WORK}"/unixtop-* && source_directory="$(pwd)"

    # Master HEAD ships a proper cross-friendly Makefile that accepts
    # MODULE=solaris and overrides CC/CFLAGS/LDFLAGS/LIBS from the
    # environment. Use it directly rather than rolling our own gcc
    # invocation.
    log "  Building unixtop (MODULE=solaris)..."
    logged_make "${LOGS}/unixtop-make.log" \
        MODULE=solaris \
        CC="${CC}" \
        CFLAGS="${COMMON_CFLAGS} ${COMMON_CPPFLAGS} -D_STRUCTURED_PROC=1" \
        LDFLAGS="${COMMON_LDFLAGS}" \
        LIBS="${COMMON_LIBS} -lkstat -lm -lcurses"

    log "  Installing unixtop to staging..."
    logged_make "${LOGS}/unixtop-install.log" install \
        DESTDIR="${staging_destination}" \
        PREFIX="${PREFIX}" \
        MODULE=solaris \
        CC="${CC}"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/unixtop"
}
