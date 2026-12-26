test_that("write_eml() returns error on missing or malformed doi", {
  temp_dir <- withr::local_tempdir()

  expect_error(
    write_eml(doi = NULL, temp_dir),
    class = "movepub_error_doi_missing"
  )
  expect_error(
    write_eml(doi = c("a", "b", "c"), temp_dir),
    class = "movepub_error_doi_invalid"
  )
  expect_error(
    write_eml(doi = 10.5281, temp_dir),
    class = "movepub_error_doi_invalid"
  )
})

test_that("write_eml() returns error on invalid study_id", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  expect_error(
    write_eml(doi, temp_dir, study_id = "not_a_study_id"),
    class = "movepub_error_study_id_invalid"
  )
  expect_error(
    write_eml(doi, temp_dir, study_id = c("4", pi)),
    "more elements supplied than there are to replace",
    fixed = TRUE
  )
})

test_that("write_eml() returns error on invalid contact", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  expect_error(
    write_eml(doi, temp_dir, contact = "not_a_contact"),
    class = "movepub_error_contact_invalid"
  )
  expect_error(
    write_eml(doi, temp_dir, contact = list(not_a = "person_object")),
    class = "movepub_error_contact_invalid"
  )
})

test_that("write_eml() writes an eml.xml to a directory and returns eml
           invisibly", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  temp_dir <- withr::local_tempdir()
  result <- suppressMessages(write_eml(doi, temp_dir))

  expect_identical(list.files(temp_dir), "eml.xml")
  expect_identical(
    result$dataset$title,
    paste(
      "O_ASSEN - Eurasian oystercatchers (Haematopus ostralegus,",
      "Haematopodidae) breeding in Assen (the Netherlands)"
    )
  )
  expect_type(result, "list")
  expect_invisible(suppressMessages(write_eml(doi, temp_dir)))
})

test_that("write_eml() returns the expected eml.xml file for the example
           dataset", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  temp_dir <- withr::local_tempdir()
  result <- suppressMessages(write_eml(doi, temp_dir))

  expect_snapshot_file(
    file.path(temp_dir, "eml.xml"),
    transform = remove_uuid
  )
})

test_that("write_eml() supports a custom study_id", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  temp_dir <- withr::local_tempdir()
  result <- suppressMessages(write_eml(doi, temp_dir, study_id = 42))

  expect_identical(
    result$dataset$alternateIdentifier[[2]],
    "https://www.movebank.org/cms/webapp?gwt_fragment=page=studies,path=study42"
  )
})

test_that("write_eml() supports a custom contact", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  temp_dir <- withr::local_tempdir()
  result <- suppressMessages(write_eml(
    doi,
    temp_dir,
    contact = person(
      given = "Jean Luc",
      family = "Picard",
      email = "cptn@enterprise.trek",
      comment = c(ORCID = "0000-0001-2345-6789")
    )
  ))

  expect_identical(
    result$dataset$contact$individualName,
    list(givenName = "Jean Luc", surName = "Picard")
  )
  expect_identical(
    result$dataset$contact$electronicMailAddress,
    "cptn@enterprise.trek"
  )
  expect_identical(
    result$dataset$contact$userId,
    list(directory = "https://orcid.org/", "0000-0001-2345-6789")
  )
})

test_that("write_eml() supports disabling the derived paragraph", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  temp_dir <- withr::local_tempdir()
  result <- suppressMessages(
    write_eml(doi, temp_dir, derived_paragraph = FALSE)
  )

  expect_error(result$dataset$abstract$para[[3]]) # Subscript out of bounds
})

test_that("write_eml() writes valid EML", {
  skip_if_offline()
  doi <- "10.5281/zenodo.10053903"
  temp_dir <- withr::local_tempdir()
  result <- suppressMessages(
    write_eml(doi, temp_dir, derived_paragraph = FALSE)
  )
  expect_true(EML::eml_validate(result))
})

test_that("write_eml() can handle multiple `Issued` dates", {
  # See https://github.com/inbo/movepub/issues/113
  skip_if_offline()
  doi <- "10.5441/001/1.3hp3s250"
  temp_dir <- withr::local_tempdir()

  result <- (
    suppressMessages(write_eml(doi, temp_dir, study_id = 2911040))
  )

  expect_identical(result$dataset$pubDate, "2013-07-03")
})

test_that("write_eml() only needs a study ID for the derived paragraph", {
  skip_if_offline()
  doi <- "10.5441/001/1.3hp3s250"
  temp_dir <- withr::local_tempdir()

  expect_error(
    write_eml(doi, temp_dir),
    class = "movepub_error_study_id_missing"
  )
  expect_false(file.exists(file.path(temp_dir, "eml.xml")))

  result <- suppressMessages(
    write_eml(doi, temp_dir, derived_paragraph = FALSE)
  )
  expect_identical(
    result$dataset$alternateIdentifier,
    paste0("https://doi.org/", doi)
  )
  expect_null(result$dataset$distribution)
  expect_true(file.exists(file.path(temp_dir, "eml.xml")))
})
