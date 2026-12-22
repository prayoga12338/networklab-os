
// SPDX-License-Identifier: GPL-2.0

/*
* networklab_stats: menghitung paket IPv4 per protokol dan

* menampilkannya di /proc/networklab_stats.

* Kelompok 2 - IK25B - Token: Kelompok2-IK25B-002

*/
#include <linux/module.h>

#include <linux/init.h>

#include <linux/proc_fs.h>

#include <linux/seq_file.h>

#include <linux/skbuff.h>

#include <linux/ip.h>

#include <linux/netfilter.h>

#include <linux/netfilter_ipv4.h>

#include <net/net_namespace.h>

#define NL_TOKEN "Kelompok2-IK25B-002"

#define NL_PROC  "networklab_stats"

enum { P_TCP, P_UDP, P_ICMP, P_OTHER, P_MAX };

static atomic64_t rx_cnt[P_MAX];

static atomic64_t tx_cnt[P_MAX];

static unsigned int nl_hook(void *priv, struct sk_buff *skb,
			    const struct nf_hook_state *state)

{
	atomic64_t *cnt = (state->hook == NF_INET_LOCAL_OUT) ? tx_cnt : rx_cnt;
	int idx;

	switch (ip_hdr(skb)->protocol) {
	case IPPROTO_TCP:  idx = P_TCP;   break;
	case IPPROTO_UDP:  idx = P_UDP;   break;
	case IPPROTO_ICMP: idx = P_ICMP;  break;
	default:           idx = P_OTHER; break;
	}

atomic64_inc(&cnt[idx]);
	return NF_ACCEPT;
}
static struct nf_hook_ops nl_ops[] = {
	{
		.hook     = nl_hook,
		.pf       = NFPROTO_IPV4,
		.hooknum  = NF_INET_PRE_ROUTING,
		.priority = NF_IP_PRI_FIRST,
	},
	{
		.hook     = nl_hook,
		.pf       = NFPROTO_IPV4,
		.hooknum  = NF_INET_LOCAL_OUT,
		.priority = NF_IP_PRI_FIRST,
	},
};
static int nl_show(struct seq_file *m, void *v)
{
	static const char *names[P_MAX] = { "TCP", "UDP", "ICMP", "OTHER" };
	int i;

	seq_printf(m, "NetworkLab-os | Token: %s\n", NL_TOKEN);
	seq_puts(m, "PROTO\tRX\tTX\n");
	for (i = 0; i < P_MAX; i++)
		seq_printf(m, "%s\t%lld\t%lld\n", names[i],
			   (long long)atomic64_read(&rx_cnt[i]),
			   (long long)atomic64_read(&tx_cnt[i]));
	return 0;
}

static int nl_open(struct inode *inode, struct file *file)
{
	return single_open(file, nl_show, NULL);
}

static const struct proc_ops nl_proc_ops = {
	.proc_open    = nl_open,
	.proc_read    = seq_read,
	.proc_lseek   = seq_lseek,
	.proc_release = single_release,
};

static int __init nl_init(void)
{
	int ret = nf_register_net_hooks(&init_net, nl_ops, ARRAY_SIZE(nl_ops));

	if (ret)
		return ret;
	if (!proc_create(NL_PROC, 0444, NULL, &nl_proc_ops)) {
		nf_unregister_net_hooks(&init_net, nl_ops, ARRAY_SIZE(nl_ops));
		return -ENOMEM;
	}
	pr_info("networklab_stats: dimuat. Token: %s\n", NL_TOKEN);
	return 0;
}

static void __exit nl_exit(void)
{
	remove_proc_entry(NL_PROC, NULL);
	nf_unregister_net_hooks(&init_net, nl_ops, ARRAY_SIZE(nl_ops));
	pr_info("networklab_stats: dilepas\n");
}

module_init(nl_init);

module_exit(nl_exit);

MODULE_LICENSE("GPL");

MODULE_AUTHOR("Kelompok 2 IK25B");

MODULE_DESCRIPTION("Statistik paket IPv4 per protokol di /proc");

