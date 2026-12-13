/* Program uji nl_pktstat: baca /proc/nl_pktstat dan periksa token kelompok. */
#include <stdio.h>
#include <string.h>

#define TOKEN "Kelompok2-IK25B-002"

int main(void)
{
	char line[256];
	int found = 0;
	FILE *f = fopen("/proc/nl_pktstat", "r");

	if (!f) {
		perror("buka /proc/nl_pktstat (modul sudah dimuat?)");
		return 2;
	}
	while (fgets(line, sizeof(line), f)) {
		fputs(line, stdout);
		if (strstr(line, TOKEN))
			found = 1;
	}
	fclose(f);

	if (!found) {
		fprintf(stderr, "GAGAL: token %s tidak ditemukan\n", TOKEN);
		return 1;
	}
	printf("OK: token %s muncul di keluaran modul\n", TOKEN);
	return 0;
}
