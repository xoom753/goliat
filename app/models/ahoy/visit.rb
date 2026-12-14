class Ahoy::Visit < ApplicationRecord
  self.table_name = "ahoy_visits"

  has_many :events, class_name: "Ahoy::Event"
  belongs_to :user, optional: true

  scope :latest, -> { order(started_at: :desc) }

  def user_agent_goliat?
    user_agent =~ /goliat-desktop/
  end

  def goliat_desktop_version
    gindex = user_agent.index("goliat-desktop/")
    g_version = user_agent[gindex, "goliat-desktop/0.0.x".length]
    g_version.split("/").last
  end
end
