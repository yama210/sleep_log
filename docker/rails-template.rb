# Used only during the initial `rails new` to configure Docker database access.
copy_file File.join(__dir__, "database.yml"), "config/database.yml", force: true
