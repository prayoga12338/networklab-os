NL_PKTSTAT_VERSION = 1.0
NL_PKTSTAT_SITE = $(BR2_EXTERNAL_NETWORKLAB_PATH)/package/nl-pktstat/src
NL_PKTSTAT_SITE_METHOD = local
NL_PKTSTAT_LICENSE = GPL-2.0

$(eval $(kernel-module))
$(eval $(generic-package))
