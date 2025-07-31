/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './app/views/**/*.{html,erb,html.erb}',
    './app/helpers/**/*.rb',
    './app/assets/stylesheets/**/*.css',
    './app/javascript/**/*.js',
    './node_modules/flowbite/**/*.js'
  ],
  theme: {
    extend: {
      // Add custom colors, fonts, spacing here if needed
    },
  },
  plugins: [
    require('flowbite/plugin'),                // Flowbite plugin
  ],
}
