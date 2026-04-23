module LclEmployee
  module Integration
    def self.view_paystubs(spoke)
      spoke.authenticate!
      email = spoke.claims['email']
      LaunchCoreSpoke::UI.header("Paystubs for #{email}")
      
      # Inter-spoke call to lcl-payroll
      token = spoke.options[:auth_token]
      output = `lcl-payroll /status --auth-token=#{token}`
      puts output
    end

    def self.view_schedule(spoke)
      spoke.authenticate!
      email = spoke.claims['email']
      LaunchCoreSpoke::UI.header("Schedule for #{email}")
      
      # Inter-spoke call to lcl-timeclock
      token = spoke.options[:auth_token]
      output = `lcl-timeclock /sync LCL #{email} --auth-token=#{token}`
      puts output
    end
  end
end
