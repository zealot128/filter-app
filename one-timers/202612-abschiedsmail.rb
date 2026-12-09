# Abschiedsmail an alle aktiven Abonnenten (HRfilter wird eingestellt).
#   Testmail:  bin/rails runner one-timers/202612-abschiedsmail.rb test@example.com
#   Versand:   SEND=1 bin/rails runner one-timers/202612-abschiedsmail.rb
if (test_email = ARGV.first)
  sub = MailSubscription.confirmed.undeleted.first.dup
  sub.email = test_email
  SubscriptionMailer.farewell_mail(sub).deliver_now
  puts "Testmail an #{test_email} verschickt"
  exit
end

scope = MailSubscription.confirmed.undeleted
puts "#{scope.count} aktive Abonnenten"
abort 'Trockenlauf – zum Versenden SEND=1 setzen' unless ENV['SEND'] == '1'

sent = 0
scope.find_each do |s|
  SubscriptionMailer.farewell_mail(s).deliver_now
  sent += 1
  sleep 0.5
rescue StandardError => e
  warn "#{s.id}: #{e.class} #{e.message}"
end
puts "#{sent} Mails verschickt"
