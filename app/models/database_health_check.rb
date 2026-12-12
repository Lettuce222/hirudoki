class DatabaseHealthCheck
  def self.healthy?
    ActiveRecord::Base.with_connection { |connection| connection.select_value("SELECT 1") }
    true
  rescue ActiveRecord::ActiveRecordError
    false
  end
end
