Adds PostgreSQL support via new database driver `user.postgres`. It follows
the same `weedb` interface used by the SQLite and MySQL database drivers,
including transaction and schema helpers.

At this point, it should be considered a "beta" version.

## Requirements

- Python 3.7 or later.
- WeeWX 5.7 or later.
- PostgreSQL to which you have admin privileges. Tested on PostgreSQL v18.
- `psycopg` v3. This is the client library for PostgreSQL.

## Installation

### Set up the PostgreSQL database

Using `psql`, create a user for WeeWX. The username and password can be whatever
you like. You will also need to give permission for the user to create
databases.

In this example, we login using the client tool `psql`, then create a user named
`weewx` with the password `weewx`. We then allow the user to create databases.

```shell
# This is how you typically log in as the superuser postgres. Details may differ
# on your system.
sudo -u postgres psql
CREATE USER weewx WITH PASSWORD 'weewx';
ALTER USER weewx CREATEDB;
```

### Prerequisites

Activate your WeeWX virtual environment, then install
the [`psycopg`](https://pypi.org/project/psycopg/) (v3) package.

```aiignore
source ~/weewx-venv/bin/activate
pip install psycopg
```

### Install the extension

Now install the extension itself:

```shell
weectl extension install https://github.com/tkeffer/weewx-postgresql/archive/refs/heads/master.zip
```

### Check settings in weewx.conf

Take a look at your `weewx.conf` file, in particular, sections `[Databases]` and
`[DataTypes]`. Make sure they reflect the choices you made above.

#### Option `real_as_double`

The WeeWX schemas use type `REAL` for floating point values. Under MySQL and
SQLite, this resolves to an 8-byte floating point value, but under PostgreSQL,
it resolves to a 4-byte floating point value. Setting this option to `true` will
cause WeeWX to use `DOUBLE PRECISION` instead, which will result in 8-byte
values.

This option is only effective when setting up the database schema. Afterwards,
the precision is read from the schema.

### Tell WeeWX to use PostgreSQL

The previous steps added the capability to use the PostgreSQL driver. Now you
must tell WeeWX to actually use it. Look inside your `weewx.conf` for the
`[DataBindings]` section, then the `[[wx_binding]]` subsection. Edit the
`database` option to `archive_postgres`. When you're done, the section should
look something like this:

```text
[DataBindings]

    ...
    
    [[wx_binding]]
        # The database must match one of the sections in [Databases].
        # This is likely to be the only option you would want to change.
        database = archive_postgres
        ...
```

## Running tests

The extension uses the same test suite used by WeeWX to test the MySQL and
SQLite databases.

### Setup the environment

To run the test suite, three environment variables should be set:

    # Variable `PGHOST` is the location of the Postgres server. 
    export PGHOST=192.168.0.8
    # Variable `PYTHONPATH` should be set to the `bin` directory of
    # the `weewx-postgresql` extension.
    export PYTHONPATH=/path/to/the/extensions/bin/directory
    # Variable `WEEWX_TEST_DBS` is the database type to use for testing, 
    # Postgres in this case
    export WEEWX_TEST_DBS=postgres


### Setup the Postgres server

The server must be set up with specific users with specific permissions in order
to run the test suite. This can be done by a make target:

    make test-setup

### Check the `weedb` interface

Then run a single test to make sure the `weedb` interface is working as
expected:

    pytest tests/test_postgres.py

### Run the test suite

If that succeeds, run the full test suite. Change directory to the root
WeeWX directory, then run them. For example:

    cd /home/me/git/weewx    
    make test
