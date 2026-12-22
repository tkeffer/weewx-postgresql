test-setup:
	tests/setup_psql.sh

POSTGRESCLEAN="drop database if exists weewx_test;\n\
			drop database if exists weewx_test_alt;\n\
			drop database if exists weewx_test_sim;\n\
			drop database if exists weewx_test_scratch;\n\
			drop user if exists weewx;\n\
			drop user if exists weewx_full;\n\
			drop user if exists weewx_partial;\n"

test-clean:
	echo $(POSTGRESCLEAN) | psql --username=admin  --password --dbname=postgres >/dev/null