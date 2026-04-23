require 'sqlite3'
require 'fileutils'

module LclEmployee
  LIB_DIR = File.expand_path('lcl_employee', __dir__)
  
  autoload :Profile,     File.join(LIB_DIR, 'profile')
  autoload :Onboarding,  File.join(LIB_DIR, 'onboarding')
  autoload :Integration, File.join(LIB_DIR, 'integration')
  autoload :DB,          File.join(LIB_DIR, 'db')

  class << self
    def db
      @db ||= DB.connect
    end
  end
end
