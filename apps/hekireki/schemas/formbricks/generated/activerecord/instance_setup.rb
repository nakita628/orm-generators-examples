# Singleton row recording that the instance's initial setup has happened (ENG-7313).
#
# "Fresh instance" used to be derived from `user.count() === 0`, which re-arms the unauthenticated
# administrator sign-up whenever the last user deletes their account. Once this row exists the
# instance is never fresh again, whatever the user count. The fixed `id` is what keeps it a
# singleton: a second insert collides on the primary key.
class InstanceSetup < ApplicationRecord
  self.table_name = "InstanceSetup"

  attribute :id, default: "instance"
end
