NL_PKTSTAT_TEST_VERSION = 1.0
NL_PKTSTAT_TEST_SITE = $(BR2_EXTERNAL_NETWORKLAB_PATH)/package/nl-pktstat-test/src
NL_PKTSTAT_TEST_SITE_METHOD = local
NL_PKTSTAT_TEST_LICENSE = GPL-2.0

define NL_PKTSTAT_TEST_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-o $(@D)/nl_pktstat_test $(@D)/nl_pktstat_test.c
endef

define NL_PKTSTAT_TEST_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nl_pktstat_test $(TARGET_DIR)/usr/bin/nl_pktstat_test
endef

$(eval $(generic-package))
