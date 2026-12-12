# Pumaの最大スレッド数とDBコネクションプールの上限を揃えるため、database.ymlと同じ環境変数を参照する。
threads ENV.fetch("RAILS_MAX_THREADS", 3)
port ENV.fetch("PORT", 3000)
plugin :tmp_restart
pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
