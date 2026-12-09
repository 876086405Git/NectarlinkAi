// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import app.nectarlink

// The app's own links: fixed addresses, https on known hosts, by key only.
// This build points at its own fork and deliberately carries no community
// links (see Links.qml): a fork that adds its own pins them here.
TestCase {
    name: "Links"

    function test_the_addresses_are_pinned() {
        compare(Links.url("repo"), "https://github.com/876086405Git/Weavela")
        compare(Links.url("releases"), "https://github.com/876086405Git/Weavela/releases")
        compare(Links.url("latestRelease"), "https://github.com/876086405Git/Weavela/releases/latest")
        compare(Links.url("privacy"), "https://github.com/876086405Git/Weavela/blob/main/docs/guide/privacy-and-security.md")
        compare(Links.url("androidSdkTerms"), "https://developer.android.com/studio/terms")
        compare(Links.url("oemUsb"), "https://developer.android.com/studio/run/oem-usb")
    }

    // The upstream author's pages belong to them, not to this build.
    function test_the_upstream_community_links_are_gone() {
        for (const key of ["discord", "x", "donate"])
            compare(Links.url(key), "", key)
    }

    function test_an_unknown_key_opens_nothing() {
        compare(Links.url("https://evil.example"), "")
        ignoreWarning(/Links: not opening/)
        verify(!Links.open("somewhere"))
    }

    function test_only_https_on_known_hosts() {
        verify(Links.allowed("https://github.com/876086405Git/Weavela"))
        verify(!Links.allowed("http://github.com/876086405Git/Weavela"))
        verify(!Links.allowed("https://github.com.evil.example/x"))
        verify(!Links.allowed("https://evil.example/?github.com"))
        verify(!Links.allowed("javascript:alert(1)"))
        for (const key of ["repo", "releases", "latestRelease", "privacy", "androidSdkTerms", "oemUsb"])
            verify(Links.allowed(Links.url(key)), key)
    }
}