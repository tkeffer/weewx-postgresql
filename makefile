test-setup:
	tests/setup_psql.sh

# Drop every database owned by the test roles (whatever its name), then the roles.
POSTGRESCLEAN="select format('drop database if exists %I with (force)', datname) \
			from pg_database \
			where datdba in (select oid from pg_roles where rolname in ('weewx','weewx_full','weewx_partial')) \
			\\gexec\n\
			drop database if exists weewx_test with (force);\n\
			drop database if exists weewx_test_alt with (force);\n\
			drop database if exists weewx_test_sim with (force);\n\
			drop database if exists weewx_test_scratch with (force);\n\
			drop user if exists weewx;\n\
			drop user if exists weewx_full;\n\
			drop user if exists weewx_partial;\n"

test-clean:
	echo $(POSTGRESCLEAN) | psql --username=admin  --password --dbname=postgres >/dev/null