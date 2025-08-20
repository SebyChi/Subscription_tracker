const { transform } = require('esbuild')

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './app/views/**/*.erb',
    './app/helpers/**/*.rb',
    './app/assets/stylesheets/**/*.css',
    './app/javascript/**/*.js',
    './node_modules/flowbite/**/*.js'
  ],
  theme: {
    extend: {
      keyframes: {
        big:{
          '0%, 100%': {transform: 'scale(1)'},
          '25%, 75%': {transform: 'scale(2.5)'},
          '50%': {transform: 'scale(5)'},
        },
      },
      animation:{
        'big-pulse': 'big 1s linear infinite',
      },
      fontFamily: {
        sans: ['Montserrat', 'sans-serif'],
      },
    },
  },
  plugins: [
    require('flowbite/plugin'),
    require('tailwindcss')
  ],
}
