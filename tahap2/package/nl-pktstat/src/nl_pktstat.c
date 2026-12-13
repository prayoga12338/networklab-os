// SPDX-License-Identifier: GPL-2.0
/*
 * NetworkLab-os - modul kernel B1: statistik paket per protokol.
 * Menyajikan /proc/nl_pktstat (hanya baca). Dapat di-load dan di-unload.
 */
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/skbuff.h>
#include <linux/ip.h>
#include <linux/in.h>
#include <linux/atomic.h>
#include <linux/netfilter.h>
#include <linux/netfilter_ipv4.h>
#include <net/net_namespace.h>

#define NL_TOKEN "Kelompok2-IK25B-002"
#define NL_PROC_NAME "nl_pktstat"

static atomic64_t nl_total = ATOMIC64_INIT(0);
static atomic64_t nl_tcp = ATOMIC64_INIT(0);
static atomic64_t nl_udp = ATOMIC64_INIT(0);
static atomic64_t nl_icmp = ATOMIC64_INIT(0);
static atomic64_t nl_other = ATOMIC64_INIT(0);

static unsigned int nl_hook(void *priv, struct sk_buff *skb,
			    const struct nf_hook_state *state)
{
	const struct iphdr *iph;

	if (!skb)
		return NF_ACCEPT;

	iph = ip_hdr(skb);
	if (!iph)
		return NF_ACCEPT;

	atomic64_inc(&nl_total);
	switch (iph->protocol) {
	case IPPROTO_TCP:
		atomic64_inc(&nl_tcp);
		break;
	case IPPROTO_UDP:
		atomic64_inc(&nl_udp);
		break;
	case IPPROTO_ICMP:
		atomic64_inc(&nl_icmp);
		break;
	default:
		atomic64_inc(&nl_other);
		break;
	}
	return NF_ACCEPT;
}

static struct nf_hook_ops nl_ops = {
	.hook = nl_hook,
	.pf = NFPROTO_IPV4,
	.hooknum = NF_INET_PRE_ROUTING,
	.priority = NF_IP_PRI_FIRST,
};

static int nl_show(struct seq_file *m, void *v)
{
	seq_printf(m, "NetworkLab-os packet statistics\n");
	seq_printf(m, "token: %s\n", NL_TOKEN);
	seq_printf(m, "total: %lld\n", (long long)atomic64_read(&nl_total));
	seq_printf(m, "tcp:   %lld\n", (long long)atomic64_read(&nl_tcp));
	seq_printf(m, "udp:   %lld\n", (long long)atomic64_read(&nl_udp));
	seq_printf(m, "icmp:  %lld\n", (long long)atomic64_read(&nl_icmp));
	seq_printf(m, "other: %lld\n", (long long)atomic64_read(&nl_other));
	return 0;
}

static int nl_open(struct inode *inode, struct file *file)
{
	return single_open(file, nl_show, NULL);
}

static const struct proc_ops nl_proc_ops = {
	.proc_open = nl_open,
	.proc_read = seq_read,
	.proc_lseek = seq_lseek,
	.proc_release = single_release,
};

static int __init nl_init(void)
{
	int ret;

	if (!proc_create(NL_PROC_NAME, 0444, NULL, &nl_proc_ops))
		return -ENOMEM;

	ret = nf_register_net_hook(&init_net, &nl_ops);
	if (ret) {
		remove_proc_entry(NL_PROC_NAME, NULL);
		return ret;
	}
	pr_info("nl_pktstat: dimuat, token %s\n", NL_TOKEN);
	return 0;
}

static void __exit nl_exit(void)
{
	nf_unregister_net_hook(&init_net, &nl_ops);
	remove_proc_entry(NL_PROC_NAME, NULL);
	pr_info("nl_pktstat: dilepas\n");
}

module_init(nl_init);
module_exit(nl_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Kelompok2-IK25B-002");
MODULE_DESCRIPTION("NetworkLab-os: statistik paket IPv4 per protokol di /proc/nl_pktstat");
