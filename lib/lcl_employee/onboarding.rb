module LclEmployee
  module Onboarding
    REQUIRED_DOCS = {
      ssn: "Social Security Number",
      id_front: "Government ID (Front)",
      id_back: "Government ID (Back)",
      w4: "Signed W-4 Form",
      residency: "Proof of Residency (Utility Bill/Lease)",
      direct_deposit: "Direct Deposit Authorization / Voided Check"
    }.freeze

    def self.run(spoke)
      spoke.authenticate!
      sub = spoke.args.shift

      case sub
      when '/status' then show_status(spoke)
      when '/submit' then submit_doc(spoke)
      else
        LaunchCoreSpoke::UI.header("Employee Onboarding")
        puts "  /onboarding /status    Check your onboarding progress"
        puts "  /onboarding /submit    Submit a required document"
      end
    end

    def self.show_status(spoke)
      user_id = spoke.claims['user_id']
      db = LclEmployee.db
      submissions = db.execute("SELECT doc_type, status FROM onboarding_docs WHERE user_id = ?", [user_id])
      
      LaunchCoreSpoke::UI.header("Onboarding Status: #{spoke.claims['email']}")
      
      REQUIRED_DOCS.each do |key, label|
        sub = submissions.find { |s| s['doc_type'] == key.to_s }
        status = sub ? "\e[32m[#{sub['status'].upcase}]\e[0m" : "\e[31m[MISSING]\e[0m"
        puts "  #{status.ljust(20)} #{label}"
      end
    end

    def self.submit_doc(spoke)
      type = spoke.options[:type]
      path = spoke.options[:path]

      unless REQUIRED_DOCS.key?(type&.to_sym)
        LaunchCoreSpoke::UI.error("Invalid document type. Valid types: #{REQUIRED_DOCS.keys.join(', ')}")
        return
      end

      unless path && File.exist?(path)
        LaunchCoreSpoke::UI.error("File not found at: #{path}")
        return
      end

      # In a real environment, we would upload to FTP/S3 here. 
      # For now, we simulate by moving to the tenant's data store.
      tenant = spoke.claims['company_id'] || 'LCL'
      dest_dir = File.expand_path("../../data/tenants/#{tenant}/onboarding/#{spoke.claims['user_id']}", __dir__)
      FileUtils.mkdir_p(dest_dir)
      
      dest_path = File.join(dest_dir, File.basename(path))
      FileUtils.cp(path, dest_path)

      db = LclEmployee.db
      db.execute("INSERT OR REPLACE INTO onboarding_docs (user_id, doc_type, file_path, status, submitted_at) VALUES (?, ?, ?, ?, ?)",
                 [spoke.claims['user_id'], type.to_s, dest_path, 'pending', Time.now.to_s])

      LaunchCoreSpoke::UI.success("Document '#{type}' submitted successfully for review.")
    end
  end
end
