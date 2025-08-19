import { application } from "./application"
import { eagerLoadControllersFrom } from "../../assets/javascripts/stimulus-loading"
eagerLoadControllersFrom("controllers", application)

import PreferencesController from "./preferences_controller"
application.register("preferences", PreferencesController)
