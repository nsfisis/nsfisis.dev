module Nuldoc
  module Commands
    class Publish
      DraftEntry = Data.define(:dir_path, :file_path) do
        def slug
          File.basename(file_path, '.*')
        end

        # Directory holding the draft's asset files (e.g. images, slides.pdf), if any.
        def asset_dir_path
          File.join(File.dirname(file_path), slug)
        end
      end

      def self.run(config, date:)
        new(config).run(date: date)
      end

      def initialize(config)
        @config = config
      end

      def run(date:)
        unless date&.match?(/\A\d{4}-\d{2}-\d{2}\z/) && Date.valid_date?(*date.split('-').map(&:to_i))
          abort 'Usage: nuldoc publish <date>  (date must be YYYY-MM-DD)'
        end

        drafts = collect_drafts
        abort 'No drafts found.' if drafts.empty?

        draft = drafts.size == 1 ? drafts.first : choose_draft(drafts)
        publish(draft, date)
      end

      private

      def content_dir
        File.join(Dir.pwd, @config.locations.content_dir)
      end

      def collect_drafts
        { 'posts' => '*.md', 'slides' => '*.toml' }.flat_map do |dir_path, pattern|
          draft_dir = File.join(content_dir, dir_path, Draft::DIR_NAME)
          Dir.glob(File.join(draft_dir, pattern)).sort.map do |file_path|
            DraftEntry.new(dir_path: dir_path, file_path: file_path)
          end
        end
      end

      def choose_draft(drafts)
        drafts.each.with_index(1) do |draft, i|
          puts "#{i}) #{relative_path(draft.file_path)}"
        end
        loop do
          print "Select a draft to publish [1-#{drafts.size}]: "
          input = $stdin.gets
          abort if input.nil?

          index = Integer(input.strip, exception: false)
          return drafts[index - 1] if index&.between?(1, drafts.size)
        end
      end

      def publish(draft, date)
        if draft.slug.match?(/\ATODO(-\d+)?\z/)
          abort "Rename #{relative_path(draft.file_path)} to a proper slug before publishing."
        end

        dest_dir = File.join(content_dir, draft.dir_path, date)
        dest_file_path = File.join(dest_dir, File.basename(draft.file_path))
        dest_asset_dir_path = File.join(dest_dir, draft.slug)
        [dest_file_path, dest_asset_dir_path].each do |path|
          abort "#{relative_path(path)} already exists." if File.exist?(path)
        end

        content = File.read(draft.file_path)
        content = update_revision_date(content, date, draft.file_path)
        content = content.gsub("/#{draft.dir_path}/#{Draft::DIR_NAME}/", "/#{draft.dir_path}/#{date}/")

        FileUtils.mkdir_p(dest_dir)
        File.write(dest_file_path, content)
        FileUtils.rm(draft.file_path)
        FileUtils.mv(draft.asset_dir_path, dest_asset_dir_path) if File.directory?(draft.asset_dir_path)

        puts "Published #{relative_path(draft.file_path)} as #{relative_path(dest_file_path)}."
      end

      # Sets the date of the first revision, keeping the rest of the file intact.
      def update_revision_date(content, date, file_path)
        pattern = /^(\[\[(?:article|slide)\.revisions\]\]\n(?:[^\[\n].*\n|\n)*?)date = ".*"$/
        abort "No revisions found in #{relative_path(file_path)}." unless content.match?(pattern)

        content.sub(pattern) { "#{Regexp.last_match(1)}date = \"#{date}\"" }
      end

      def relative_path(path)
        path.delete_prefix("#{Dir.pwd}/")
      end
    end
  end
end
