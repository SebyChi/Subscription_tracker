import "@hotwired/turbo-rails";
import "./controllers";
import 'flowbite';
import "chartkick"
import "chartkick/chart.js"
import "Chart.bundle"
import "chartjs-adapter-date-fns"
import Rails from "@rails/ujs";
Chartkick.use(Chart)
Rails.start()
