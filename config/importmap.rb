pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js", preload: true
pin "@rails/ujs", to: "@rails--ujs.js" # @7.1.3
pin_all_from "app/javascript/controllers", under: "controllers"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "flowbite", to: "https://cdn.jsdelivr.net/npm/flowbite@3.1.2/dist/flowbite.turbo.min.js"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "chartkick", to: "chartkick.js"
pin "chart.js",   to: "chart.js"
pin "Chart.bundle", to: "Chart.bundle.js"
pin "@kurkle/color", to: "@kurkle--color.js" # @0.3.4
