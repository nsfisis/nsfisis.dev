require 'toml-rb'

module Nuldoc
  class StaffParser
    def initialize(file_path)
      @file_path = file_path
    end

    def parse
      data = TomlRB.load_file(@file_path)
      (data['staff'] || []).map do |entry|
        StaffRecord.new(
          date: parse_date(entry['date']),
          event: entry['event'],
          role: entry['role'],
          url: entry['url']
        )
      end
    end

    private

    def parse_date(value)
      if value.is_a?(Hash)
        from = Revision.string_to_date(value['from'])
        to = Revision.string_to_date(value['to'])
        from..to
      else
        Revision.string_to_date(value)
      end
    end
  end

  class PodcastParser
    def initialize(file_path)
      @file_path = file_path
    end

    def parse
      data = TomlRB.load_file(@file_path)
      (data['podcast'] || []).map do |entry|
        PodcastRecord.new(
          date: Revision.string_to_date(entry['date']),
          title: entry['title'],
          url: entry['url']
        )
      end
    end
  end

  class JobParser
    def initialize(file_path)
      @file_path = file_path
    end

    def parse
      data = TomlRB.load_file(@file_path)
      (data['job'] || []).map do |entry|
        JobRecord.new(
          from: entry['date']['from'],
          to: entry['date']['to'],
          company: entry['company'],
          url: entry['url']
        )
      end
    end
  end

  class WorkParser
    def initialize(file_path)
      @file_path = file_path
    end

    def parse
      data = TomlRB.load_file(@file_path)
      (data['work'] || []).map do |entry|
        WorkRecord.new(
          name: entry['name'],
          description: entry['description'],
          url: entry['url']
        )
      end
    end
  end
end
