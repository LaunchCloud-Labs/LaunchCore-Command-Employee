module LclEmployee
  module DB
    def self.connect
      db_dir = File.expand_path('../../data', __dir__)
      FileUtils.mkdir_p(db_dir)
      db_path = File.join(db_dir, 'employee_portal.db')
      db = SQLite3::Database.new(db_path)
      db.results_as_hash = true
      setup_schema(db)
      db
    end

    def self.setup_schema(db)
      db.execute <<-SQL
        CREATE TABLE IF NOT EXISTS profiles (
          user_id INTEGER PRIMARY KEY,
          email TEXT UNIQUE,
          phone TEXT,
          address TEXT,
          emergency_contact TEXT,
          updated_at DATETIME
        );
      SQL

      db.execute <<-SQL
        CREATE TABLE IF NOT EXISTS onboarding_docs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          doc_type TEXT,
          file_path TEXT,
          status TEXT,
          submitted_at DATETIME,
          UNIQUE(user_id, doc_type)
        );
      SQL
    end
  end
end
