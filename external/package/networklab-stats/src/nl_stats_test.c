#include <stdio.h>

#include <string.h>

int main(void)
{
	char line[256];
	int token_ok = 0;
	FILE *f = fopen("/proc/networklab_stats", "r");

	if (!f) {
		perror("buka /proc/networklab_stats (modul sudah di-load?)");
		return 1;
	}
	while (fgets(line, sizeof(line), f)) {
		fputs(line, stdout);
		if (strstr(line, "Kelompok2-IK25B-002"))
			token_ok = 1;
	}
	fclose(f);
	puts(token_ok ? "[OK] token kelompok muncul" : "[GAGAL] token tidak ada");
	return token_ok ? 0 : 2;
}
