\name{export_module1}
\alias{export_module1}
\title{Export Module 1 inventory results}
\usage{export_module1(x, file = "Module1_results.xlsx", overwrite = TRUE)}
\arguments{
\item{x}{A forest_structure_analysis result or long-form inventory accepted by structure_analysis.}
\item{file}{Output Excel workbook path.}
\item{overwrite}{Logical; replace an existing file.}
}
\description{Exports supported Module 1 results as consolidated scientific tables, with methods and references in the Description worksheet.}
\details{Requires the optional openxlsx package. Missing or undefined values are blank. Numeric formatting does not round stored values. Unsupported tables are omitted. Descriptive plot statistics are not design-based estimates of sampling precision.}
\value{Invisibly returns the normalized workbook path.}
