Select *
from Portfolio_Project..CovidDeath$
where continent is not null
order by 3,4

--select *
--from [Portfolio_Project]..[CovidVaccinations$]
--order by 3,4

select Location,date,total_cases,new_cases,total_deaths,population
from Portfolio_Project..CovidDeath$
order by 1,2

select Location,date,Population,total_cases,total_deaths,(Total_deaths/Total_cases)*100 as DeathPercentage
from Portfolio_Project..CovidDeath$
--where location like '%India%'
order by 1,2


select Location,Population,max(total_cases) as HighestInfectionCount,max(total_cases/population)*100 as PercentagePopulationInfected
from Portfolio_Project..CovidDeath$
group by Location,Population
order by PercentagePopulationInfected desc



select continent,max(cast(total_deaths as int)) as totalDeathCount,max(total_deaths/population)*100 as PercentagePopulationdied
from Portfolio_Project..CovidDeath$
where continent is not null
group by continent
order by totalDeathCount desc

select date,sum(new_cases) as total_cases,sum(cast(new_deaths as int)) as total_deaths,sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from Portfolio_Project..CovidDeath$
where continent is not null
group by date
order by 1,2

--use CTE
;WITH PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated) AS 
(
    SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS INT)) 
            OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
    FROM Portfolio_Project..CovidDeath$ dea
    JOIN Portfolio_Project..CovidVaccinations$ vac
        ON dea.location = vac.location 
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *,
       (RollingPeopleVaccinated / population) * 100 AS PercentPopulationVaccinated
FROM PopvsVac;

--use temp
drop table if exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
    Continent NVARCHAR(255),
    Location NVARCHAR(255),
    Date DATETIME,
    Population NUMERIC,
    New_vaccinations NUMERIC,
    RollingPeopleVaccinated NUMERIC
);
INSERT INTO #PercentPopulationVaccinated
    SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS INT)) 
            OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
    FROM Portfolio_Project..CovidDeath$ dea
    JOIN Portfolio_Project..CovidVaccinations$ vac
        ON dea.location = vac.location 
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL


-- If you want to see the percentage
SELECT *, 
       (RollingPeopleVaccinated / Population) * 100 AS PercentPopulationVaccinated
FROM #PercentPopulationVaccinated;

--creating view to store data for later visualisation
CREATE VIEW PercentPopulationVaccinated AS
SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS INT)) 
        OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM Portfolio_Project..CovidDeath$ dea
JOIN Portfolio_Project..CovidVaccinations$ vac
    ON dea.location = vac.location 
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

Select *
from PercentPopulationVaccinated

