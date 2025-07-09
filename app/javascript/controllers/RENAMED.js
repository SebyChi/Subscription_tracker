import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"

application.register("search", SearchController)
eagerLoadControllersFrom("./controllers", application)