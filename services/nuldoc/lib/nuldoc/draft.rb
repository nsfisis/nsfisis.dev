module Nuldoc
  # Contents placed under content/{posts,slides}/_draft/ are drafts and excluded from the build.
  module Draft
    DIR_NAME = '_draft'.freeze

    def self.path?(path, base_dir)
      path.delete_prefix("#{base_dir}/").start_with?("#{DIR_NAME}/")
    end
  end
end
